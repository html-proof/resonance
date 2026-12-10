//! Playback orchestration.
//!
//! The backend owns playback *state* (queue, shuffle/repeat, progress, history)
//! and decides which authorized source a client may play. Audio decoding and
//! output happen in the clients. Every response re-resolves the source, so an
//! expired URL is fixed by calling `GET /playback/sessions/{id}` again.

use rand::{SeedableRng, rngs::StdRng};
use uuid::Uuid;

use crate::{
    auth::AuthUser,
    error::{AppError, AppResult},
    models::playback::{
        ContextType, CreatePlaybackSessionRequest, PlaybackAvailability, PlaybackContext, PlaybackEventRequest,
        PlaybackEventType, PlaybackProgressRequest, PlaybackProgressResponse, PlaybackResolution, PlaybackSessionDto,
        PlaybackSessionView, PlaybackState, Quality, QueueAction, RepeatMode, UpdatePlaybackSessionRequest,
    },
    repositories::{
        library,
        playback_sessions::{self, SessionRecord, SessionWrite},
    },
    services::{
        catalog_fallback,
        queue::{Advance, AdvanceReason, PlayQueue, Previous},
        recommendations::{PlayOutcome, Signal},
        users,
    },
    state::AppState,
};

/// Plays shorter than this (and not completed) are not written to history.
pub const MIN_HISTORY_SECONDS: u32 = 5;
const UP_NEXT_PREVIEW: usize = 20;

fn not_found() -> AppError {
    AppError::not_found("Playback session")
}

fn rng() -> StdRng {
    StdRng::from_entropy()
}

fn queue_of(record: &SessionRecord) -> PlayQueue {
    let order = record.shuffle_order.iter().filter_map(|i| usize::try_from(*i).ok()).collect();
    PlayQueue::from_parts(
        record.queue.clone(),
        order,
        usize::try_from(record.queue_position).unwrap_or(0),
        record.shuffle,
        RepeatMode::parse(&record.repeat_mode),
    )
}

fn context_of(record: &SessionRecord) -> Option<PlaybackContext> {
    let kind = ContextType::parse(record.context_type.as_deref()?)?;
    Some(PlaybackContext { kind, id: record.context_id.clone() })
}

fn to_dto(record: &SessionRecord, queue: &PlayQueue) -> PlaybackSessionDto {
    PlaybackSessionDto {
        id: record.id,
        song_seokey: record.song_seokey.clone(),
        state: PlaybackState::parse(&record.playback_state),
        progress_seconds: record.progress_seconds.max(0) as u32,
        duration_seconds: record.duration_seconds.map(|d| d.max(0) as u32),
        quality: record.quality.parse().unwrap_or_default(),
        queue: queue.items().to_vec(),
        queue_index: queue.current_index().map(|i| i as u32),
        up_next: queue.up_next(UP_NEXT_PREVIEW),
        up_next_total: u32::try_from(queue.up_next_total()).unwrap_or(u32::MAX),
        shuffle: queue.shuffle(),
        repeat_mode: queue.repeat(),
        context: context_of(record),
        device_id: record.device_id,
        started_at: record.started_at,
        updated_at: record.updated_at,
    }
}

struct Draft {
    state: PlaybackState,
    progress: u32,
    duration: Option<u32>,
    quality: Quality,
    context_type: Option<&'static str>,
    context_id: Option<String>,
}

impl Draft {
    fn from_record(record: &SessionRecord) -> Self {
        Self {
            state: PlaybackState::parse(&record.playback_state),
            progress: record.progress_seconds.max(0) as u32,
            duration: record.duration_seconds.map(|d| d.max(0) as u32),
            quality: record.quality.parse().unwrap_or_default(),
            context_type: record.context_type.as_deref().and_then(ContextType::parse).map(ContextType::as_str),
            context_id: record.context_id.clone(),
        }
    }

    fn write(&self, queue: &PlayQueue) -> AppResult<SessionWrite> {
        let song = queue.current().ok_or_else(|| AppError::validation("The queue is empty"))?;
        Ok(SessionWrite {
            song_seokey: song.to_owned(),
            playback_state: self.state.as_str(),
            progress_seconds: self.progress as i32,
            duration_seconds: self.duration.map(|d| d as i32),
            quality: self.quality.as_str(),
            queue: queue.items().to_vec(),
            queue_position: queue.position() as i32,
            shuffle: queue.shuffle(),
            shuffle_order: queue.stored_order().into_iter().map(|i| i as i32).collect(),
            repeat_mode: queue.repeat().as_str(),
            context_type: self.context_type,
            context_id: self.context_id.clone(),
        })
    }
}

/// Builds the response: current song metadata plus a freshly resolved source.
async fn view(state: &AppState, record: SessionRecord, queue_ended: bool) -> AppResult<PlaybackSessionView> {
    let queue = queue_of(&record);
    let session = to_dto(&record, &queue);
    let song = match catalog_fallback::song(state, &record.song_seokey).await {
        Ok(song) => Some(song),
        Err(AppError::NotFound(_)) => None,
        Err(error) => {
            tracing::warn!(%error, song = record.song_seokey, "could not load current song metadata");
            None
        }
    };
    let playback = match &song {
        Some(song) => state.playback.resolve(&state.cache, song, session.quality).await,
        None => PlaybackResolution {
            availability: PlaybackAvailability::unavailable(
                "song_unavailable",
                "This song is currently unavailable in the catalogue",
            ),
            source: None,
        },
    };
    Ok(PlaybackSessionView { session, current_song: song, playback, queue_ended })
}

/// How a play ended.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum Ending {
    Completed,
    /// The listener moved on (skip, next, picked another queue item).
    Skipped,
    /// Stopped, ended the session or replaced the queue.
    Stopped,
}

/// Writes the play to the history (if long enough) and returns the listening
/// signal to send once the transaction has committed.
#[allow(clippy::too_many_arguments)]
async fn record_play(
    tx: &mut sqlx::Transaction<'_, sqlx::Postgres>,
    user_id: Uuid,
    record: &SessionRecord,
    seokey: &str,
    progress: u32,
    duration: Option<u32>,
    ending: Ending,
) -> AppResult<Option<Signal>> {
    let completed = ending == Ending::Completed;
    let outcome = PlayOutcome::classify(progress, duration, completed, ending == Ending::Skipped);
    if completed || progress >= MIN_HISTORY_SECONDS {
        let progress = if completed { duration.unwrap_or(progress) } else { progress };
        library::insert_history(
            &mut **tx,
            library::HistoryEntry {
                user_id,
                seokey,
                session_id: Some(record.id),
                progress_seconds: progress as i32,
                duration_seconds: duration.map(|d| d as i32),
                completed,
                skipped: outcome.is_skip(),
                source: record.context_type.as_deref(),
            },
        )
        .await?;
    } else if !outcome.is_skip() {
        // A few seconds without skipping says nothing either way.
        return Ok(None);
    }
    Ok(Some(Signal::Play { user_id, seokey: seokey.to_owned(), outcome, at: chrono::Utc::now() }))
}

pub async fn create(
    state: &AppState,
    user: AuthUser,
    req: CreatePlaybackSessionRequest,
) -> AppResult<PlaybackSessionView> {
    let song = catalog_fallback::song(state, &req.song_seokey).await?;
    let quality = match req.quality {
        Some(q) => q,
        None => users::settings(state, user.user_id).await?.audio_quality,
    };
    let items = req.queue.unwrap_or_else(|| vec![req.song_seokey.clone()]);
    let queue = PlayQueue::new(items, req.queue_index.unwrap_or(0) as usize, req.shuffle, req.repeat_mode, &mut rng());

    let draft = Draft {
        state: PlaybackState::Playing,
        progress: req.progress_seconds,
        duration: song.duration_seconds,
        quality,
        context_type: req.context.as_ref().map(|c| c.kind.as_str()),
        context_id: req.context.as_ref().and_then(|c| c.id.clone()),
    };
    let write = draft.write(&queue)?;

    let mut tx = state.db.begin().await?;
    if let Some(device_id) = user.device_id {
        playback_sessions::delete_for_device(&mut tx, user.user_id, device_id).await?;
    }
    let record = playback_sessions::insert(&mut tx, user.user_id, user.device_id, &write).await?;
    playback_sessions::prune(&mut tx, user.user_id).await?;
    library::touch_recently_played(&mut *tx, user.user_id, "song", &record.song_seokey).await?;
    if let Some(context) = &req.context
        && let (Some(kind), Some(id)) = (context.kind.recently_played_type(), &context.id)
    {
        library::touch_recently_played(&mut *tx, user.user_id, kind, id).await?;
    }
    tx.commit().await?;

    tracing::debug!(session = %record.id, song = record.song_seokey, "playback session created");
    view(state, record, false).await
}

pub async fn get(state: &AppState, user: AuthUser, id: Uuid) -> AppResult<PlaybackSessionView> {
    let record = playback_sessions::find(&state.db, id, user.user_id).await?.ok_or_else(not_found)?;
    view(state, record, false).await
}

/// Most recently updated session, for "resume where you left off".
pub async fn latest(state: &AppState, user: AuthUser) -> AppResult<PlaybackSessionView> {
    let record = playback_sessions::latest(&state.db, user.user_id).await?.ok_or_else(not_found)?;
    view(state, record, false).await
}

pub async fn update(
    state: &AppState,
    user: AuthUser,
    id: Uuid,
    req: UpdatePlaybackSessionRequest,
) -> AppResult<PlaybackSessionView> {
    let mut tx = state.db.begin().await?;
    let record = playback_sessions::find_for_update(&mut tx, id, user.user_id).await?.ok_or_else(not_found)?;
    let mut queue = queue_of(&record);
    let mut draft = Draft::from_record(&record);
    let mut queue_ended = false;
    // `progress_seconds` is the position at the time of the request, i.e. in
    // the song that was current before any queue action is applied.
    if let Some(progress) = req.progress_seconds {
        draft.progress = progress;
    }
    if let Some(duration) = req.duration_seconds {
        draft.duration = Some(duration);
    }
    let (position_before, duration_before) = (draft.progress, draft.duration);
    // Jumping elsewhere in the same queue or pressing "next" is moving on;
    // replacing the queue is starting something new.
    let moved_on = req.queue.is_none() && (req.queue_index.is_some() || req.action == Some(QueueAction::Next));
    {
        let mut rng = rng();
        if let Some(items) = req.queue {
            queue.replace(items, req.queue_index.map(|i| i as usize), &mut rng);
        } else if let Some(index) = req.queue_index
            && !queue.jump_to(index as usize)
        {
            return Err(AppError::field("queue_index", "is outside the queue"));
        }
        if let Some(shuffle) = req.shuffle
            && shuffle != queue.shuffle()
        {
            queue.set_shuffle(shuffle, &mut rng);
        }
        if let Some(repeat) = req.repeat_mode {
            queue.set_repeat(repeat);
        }
        match req.action {
            Some(QueueAction::Next) => match queue.advance(AdvanceReason::UserSkip, &mut rng) {
                Advance::Moved => draft.progress = 0,
                Advance::Ended => {
                    queue_ended = true;
                    draft.state = PlaybackState::Stopped;
                }
            },
            Some(QueueAction::Previous) => match queue.previous(draft.progress) {
                Previous::Restart | Previous::Moved => draft.progress = 0,
            },
            None => {}
        }
    }
    if let Some(quality) = req.quality {
        draft.quality = quality;
    }
    if let Some(s) = req.state {
        draft.state = s;
    }

    let current = queue.current().ok_or_else(|| AppError::validation("The queue is empty"))?.to_owned();
    let mut signal = None;
    if current != record.song_seokey {
        let ending = if moved_on { Ending::Skipped } else { Ending::Stopped };
        signal =
            record_play(&mut tx, user.user_id, &record, &record.song_seokey, position_before, duration_before, ending)
                .await?;
        library::touch_recently_played(&mut *tx, user.user_id, "song", &current).await?;
        draft.progress = 0;
        draft.duration = None;
    }

    let updated = playback_sessions::update(&mut tx, id, &draft.write(&queue)?).await?;
    tx.commit().await?;
    if let Some(signal) = signal {
        state.signals.send(signal);
    }
    view(state, updated, queue_ended).await
}

pub async fn event(state: &AppState, user: AuthUser, req: PlaybackEventRequest) -> AppResult<PlaybackSessionView> {
    let mut tx = state.db.begin().await?;
    let record =
        playback_sessions::find_for_update(&mut tx, req.session_id, user.user_id).await?.ok_or_else(not_found)?;
    let mut queue = queue_of(&record);
    let mut draft = Draft::from_record(&record);
    if let Some(d) = req.duration_seconds {
        draft.duration = Some(d);
    }
    let position = req.position_seconds;
    let song = record.song_seokey.clone();
    let mut queue_ended = false;
    let mut signal = None;

    let advance_reason = match req.event {
        PlaybackEventType::Play | PlaybackEventType::Resume => {
            draft.state = PlaybackState::Playing;
            draft.progress = position;
            None
        }
        PlaybackEventType::Pause => {
            draft.state = PlaybackState::Paused;
            draft.progress = position;
            None
        }
        PlaybackEventType::Seek => {
            draft.progress = position;
            None
        }
        PlaybackEventType::Stop => {
            signal =
                record_play(&mut tx, user.user_id, &record, &song, position, draft.duration, Ending::Stopped).await?;
            draft.state = PlaybackState::Stopped;
            draft.progress = position;
            None
        }
        PlaybackEventType::Error => {
            tracing::warn!(
                session = %record.id,
                song,
                error_code = req.error_code.as_deref().unwrap_or("unknown"),
                "client reported playback error"
            );
            draft.state = PlaybackState::Error;
            draft.progress = position;
            None
        }
        PlaybackEventType::Complete => {
            signal =
                record_play(&mut tx, user.user_id, &record, &song, position, draft.duration, Ending::Completed).await?;
            Some(AdvanceReason::TrackEnded)
        }
        PlaybackEventType::Skip => {
            signal =
                record_play(&mut tx, user.user_id, &record, &song, position, draft.duration, Ending::Skipped).await?;
            Some(AdvanceReason::UserSkip)
        }
    };

    if let Some(reason) = advance_reason {
        let outcome = queue.advance(reason, &mut rng());
        match outcome {
            Advance::Moved => {
                draft.state = PlaybackState::Playing;
                draft.progress = 0;
                let next = queue.current().unwrap_or_default().to_owned();
                if next != song {
                    draft.duration = None;
                }
                library::touch_recently_played(&mut *tx, user.user_id, "song", &next).await?;
            }
            Advance::Ended => {
                queue_ended = true;
                draft.state = PlaybackState::Completed;
                draft.progress = draft.duration.unwrap_or(position);
            }
        }
    }

    let updated = playback_sessions::update(&mut tx, record.id, &draft.write(&queue)?).await?;
    tx.commit().await?;
    if let Some(signal) = signal {
        state.signals.send(signal);
    }
    view(state, updated, queue_ended).await
}

pub async fn progress(
    state: &AppState,
    user: AuthUser,
    req: PlaybackProgressRequest,
) -> AppResult<PlaybackProgressResponse> {
    let (progress, playback_state, updated_at) = playback_sessions::update_progress(
        &state.db,
        req.session_id,
        user.user_id,
        req.position_seconds as i32,
        req.duration_seconds.map(|d| d as i32),
        req.state.map(PlaybackState::as_str),
    )
    .await?
    .ok_or_else(not_found)?;
    Ok(PlaybackProgressResponse {
        session_id: req.session_id,
        progress_seconds: progress.max(0) as u32,
        state: PlaybackState::parse(&playback_state),
        updated_at,
    })
}

/// Ends a session, recording the final partial play.
pub async fn end(state: &AppState, user: AuthUser, id: Uuid) -> AppResult<()> {
    let mut tx = state.db.begin().await?;
    let record = playback_sessions::find_for_update(&mut tx, id, user.user_id).await?.ok_or_else(not_found)?;
    let state_now = PlaybackState::parse(&record.playback_state);
    let mut signal = None;
    if !matches!(state_now, PlaybackState::Completed | PlaybackState::Stopped) {
        signal = record_play(
            &mut tx,
            user.user_id,
            &record,
            &record.song_seokey,
            record.progress_seconds.max(0) as u32,
            record.duration_seconds.map(|d| d.max(0) as u32),
            Ending::Stopped,
        )
        .await?;
    }
    playback_sessions::delete(&mut *tx, id, user.user_id).await?;
    tx.commit().await?;
    if let Some(signal) = signal {
        state.signals.send(signal);
    }
    Ok(())
}
