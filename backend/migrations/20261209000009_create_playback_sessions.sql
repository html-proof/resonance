-- One row per active listening session. The queue is stored as provider seokeys;
-- shuffle_order is a permutation of queue indexes used while shuffle is on.
-- Temporary media URLs are never stored here.
CREATE TABLE playback_sessions (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    device_id        UUID REFERENCES user_devices (id) ON DELETE SET NULL,
    song_seokey      TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    playback_state   TEXT NOT NULL DEFAULT 'paused'
                     CHECK (playback_state IN ('playing', 'paused', 'stopped', 'completed', 'error')),
    progress_seconds INTEGER NOT NULL DEFAULT 0 CHECK (progress_seconds >= 0),
    duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
    quality          TEXT NOT NULL DEFAULT 'auto'
                     CHECK (quality IN ('auto', 'low', 'medium', 'high', 'very_high')),
    queue            TEXT[] NOT NULL DEFAULT '{}',
    queue_position   INTEGER NOT NULL DEFAULT 0 CHECK (queue_position >= 0),
    shuffle          BOOLEAN NOT NULL DEFAULT FALSE,
    shuffle_order    INTEGER[] NOT NULL DEFAULT '{}',
    repeat_mode      TEXT NOT NULL DEFAULT 'off' CHECK (repeat_mode IN ('off', 'one', 'all')),
    context_type     TEXT CHECK (context_type IS NULL OR context_type IN ('album', 'artist', 'playlist', 'chart', 'search', 'library')),
    context_id       TEXT CHECK (context_id IS NULL OR char_length(context_id) <= 200),
    started_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (cardinality(queue) <= 500)
);

CREATE INDEX playback_sessions_user_updated_idx ON playback_sessions (user_id, updated_at DESC);

CREATE TRIGGER playback_sessions_set_updated_at
    BEFORE UPDATE ON playback_sessions
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
