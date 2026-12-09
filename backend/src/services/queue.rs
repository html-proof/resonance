//! Pure play-queue logic (next/previous, shuffle, repeat).
//!
//! `items` holds the queue in its original order. `order` is the play order: a
//! permutation of item indexes (identity when shuffle is off). `position` is an
//! index into `order`.

use rand::{Rng, seq::SliceRandom};

use crate::models::playback::RepeatMode;

/// Pressing "previous" after this many seconds restarts the current track.
pub const RESTART_THRESHOLD_SECS: u32 = 3;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AdvanceReason {
    /// The user pressed "next".
    UserSkip,
    /// The current track finished playing.
    TrackEnded,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Advance {
    /// Moved to another (or, for repeat-one, the same) track.
    Moved,
    /// The queue finished and repeat is off; position stays on the last track.
    Ended,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Previous {
    /// The current track should restart from 0.
    Restart,
    Moved,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PlayQueue {
    items: Vec<String>,
    order: Vec<usize>,
    position: usize,
    shuffle: bool,
    repeat: RepeatMode,
}

impl PlayQueue {
    /// Creates a queue playing `items[start_index]` first.
    pub fn new<R: Rng + ?Sized>(
        items: Vec<String>,
        start_index: usize,
        shuffle: bool,
        repeat: RepeatMode,
        rng: &mut R,
    ) -> Self {
        let start_index = start_index.min(items.len().saturating_sub(1));
        let mut queue =
            Self { order: (0..items.len()).collect(), items, position: start_index, shuffle: false, repeat };
        if shuffle {
            queue.set_shuffle(true, rng);
        }
        queue
    }

    /// Restores a queue from storage, repairing inconsistent data.
    pub fn from_parts(
        items: Vec<String>,
        order: Vec<usize>,
        position: usize,
        shuffle: bool,
        repeat: RepeatMode,
    ) -> Self {
        let len = items.len();
        let valid_order = {
            let mut sorted = order.clone();
            sorted.sort_unstable();
            sorted == (0..len).collect::<Vec<_>>()
        };
        let order = if shuffle && valid_order { order } else { (0..len).collect() };
        let shuffle = shuffle && valid_order;
        let position = position.min(len.saturating_sub(1));
        Self { items, order, position, shuffle, repeat }
    }

    pub fn items(&self) -> &[String] {
        &self.items
    }

    pub fn is_empty(&self) -> bool {
        self.items.is_empty()
    }

    pub fn shuffle(&self) -> bool {
        self.shuffle
    }

    pub fn repeat(&self) -> RepeatMode {
        self.repeat
    }

    pub fn position(&self) -> usize {
        self.position
    }

    /// Order to persist (`shuffle_order` column); empty when not shuffled.
    pub fn stored_order(&self) -> Vec<usize> {
        if self.shuffle { self.order.clone() } else { Vec::new() }
    }

    /// Index into `items` of the current track.
    pub fn current_index(&self) -> Option<usize> {
        self.order.get(self.position).copied()
    }

    pub fn current(&self) -> Option<&str> {
        self.current_index().and_then(|i| self.items.get(i)).map(String::as_str)
    }

    /// Upcoming seokeys in play order (wrapping when repeat-all is on).
    pub fn up_next(&self, max: usize) -> Vec<String> {
        let len = self.order.len();
        if len == 0 {
            return Vec::new();
        }
        let mut upcoming = Vec::new();
        for step in 1..len {
            let pos = self.position + step;
            let pos = if pos >= len { if self.repeat == RepeatMode::All { pos - len } else { break } } else { pos };
            upcoming.push(self.items[self.order[pos]].clone());
            if upcoming.len() == max {
                break;
            }
        }
        upcoming
    }

    /// How many songs are still to come in play order: every other song when
    /// repeat-all wraps around, otherwise those after the current position.
    pub fn up_next_total(&self) -> usize {
        let len = self.order.len();
        if len == 0 {
            0
        } else if self.repeat == RepeatMode::All {
            len - 1
        } else {
            len.saturating_sub(self.position + 1)
        }
    }

    pub fn set_repeat(&mut self, repeat: RepeatMode) {
        self.repeat = repeat;
    }

    /// Turning shuffle on keeps the current track first and shuffles the rest;
    /// turning it off returns to the original order at the current track.
    pub fn set_shuffle<R: Rng + ?Sized>(&mut self, on: bool, rng: &mut R) {
        let current = self.current_index();
        if on {
            let mut rest: Vec<usize> = (0..self.items.len()).filter(|i| Some(*i) != current).collect();
            rest.shuffle(rng);
            self.order = current.into_iter().chain(rest).collect();
            self.position = 0;
        } else {
            self.order = (0..self.items.len()).collect();
            self.position = current.unwrap_or(0);
        }
        self.shuffle = on;
    }

    pub fn advance<R: Rng + ?Sized>(&mut self, reason: AdvanceReason, rng: &mut R) -> Advance {
        if self.items.is_empty() {
            return Advance::Ended;
        }
        if reason == AdvanceReason::TrackEnded && self.repeat == RepeatMode::One {
            return Advance::Moved;
        }
        if self.position + 1 < self.order.len() {
            self.position += 1;
            return Advance::Moved;
        }
        match self.repeat {
            RepeatMode::Off => Advance::Ended,
            RepeatMode::All | RepeatMode::One => {
                if self.shuffle && self.items.len() > 2 {
                    // New shuffle for the next cycle, avoiding an immediate repeat.
                    let last = self.current_index();
                    let mut order: Vec<usize> = (0..self.items.len()).collect();
                    order.shuffle(rng);
                    if order.first().copied() == last && order.len() > 1 {
                        order.swap(0, 1);
                    }
                    self.order = order;
                }
                self.position = 0;
                Advance::Moved
            }
        }
    }

    pub fn previous(&mut self, progress_seconds: u32) -> Previous {
        if progress_seconds > RESTART_THRESHOLD_SECS || self.items.is_empty() {
            return Previous::Restart;
        }
        if self.position > 0 {
            self.position -= 1;
            return Previous::Moved;
        }
        if self.repeat == RepeatMode::All && self.order.len() > 1 {
            self.position = self.order.len() - 1;
            return Previous::Moved;
        }
        Previous::Restart
    }

    /// Jumps to `items[index]`.
    pub fn jump_to(&mut self, index: usize) -> bool {
        match self.order.iter().position(|i| *i == index) {
            Some(position) => {
                self.position = position;
                true
            }
            None => false,
        }
    }

    /// Replaces the queue. Keeps the current track if it is in the new queue
    /// (or uses `start_index`), and reshuffles if shuffle is on.
    pub fn replace<R: Rng + ?Sized>(&mut self, items: Vec<String>, start_index: Option<usize>, rng: &mut R) {
        let current = self.current().map(str::to_owned);
        let start = start_index
            .filter(|i| *i < items.len())
            .or_else(|| current.and_then(|c| items.iter().position(|s| *s == c)))
            .unwrap_or(0);
        let shuffle = self.shuffle;
        *self = Self::new(items, start, false, self.repeat, rng);
        if shuffle {
            self.set_shuffle(true, rng);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use rand::{SeedableRng, rngs::StdRng};

    fn items(n: usize) -> Vec<String> {
        (0..n).map(|i| format!("song-{i}")).collect()
    }

    fn rng() -> StdRng {
        StdRng::seed_from_u64(7)
    }

    #[test]
    fn linear_playback_ends_without_repeat() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(3), 0, false, RepeatMode::Off, &mut rng);
        assert_eq!(q.current(), Some("song-0"));
        assert_eq!(q.advance(AdvanceReason::TrackEnded, &mut rng), Advance::Moved);
        assert_eq!(q.advance(AdvanceReason::UserSkip, &mut rng), Advance::Moved);
        assert_eq!(q.current(), Some("song-2"));
        assert_eq!(q.advance(AdvanceReason::TrackEnded, &mut rng), Advance::Ended);
        assert_eq!(q.current(), Some("song-2"));
    }

    #[test]
    fn repeat_all_wraps() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(2), 1, false, RepeatMode::All, &mut rng);
        assert_eq!(q.advance(AdvanceReason::TrackEnded, &mut rng), Advance::Moved);
        assert_eq!(q.current(), Some("song-0"));
        assert_eq!(q.up_next(5), vec!["song-1"]);
        assert_eq!(q.up_next_total(), 1);
    }

    #[test]
    fn up_next_total_counts_what_is_left_in_play_order() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(30), 2, false, RepeatMode::Off, &mut rng);
        assert_eq!(q.up_next_total(), 27);
        assert_eq!(q.up_next(20).len(), 20);
        q.set_repeat(RepeatMode::All);
        assert_eq!(q.up_next_total(), 29);
        q.set_repeat(RepeatMode::One);
        assert_eq!(q.up_next_total(), 27, "repeat-one still lists what follows");
        q.set_shuffle(true, &mut rng);
        assert_eq!(q.up_next_total(), 29, "shuffle puts the current song first");
        assert_eq!(PlayQueue::new(Vec::new(), 0, false, RepeatMode::All, &mut rng).up_next_total(), 0);
    }

    #[test]
    fn repeat_one_replays_on_end_but_skips_on_next() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(3), 0, false, RepeatMode::One, &mut rng);
        q.advance(AdvanceReason::TrackEnded, &mut rng);
        assert_eq!(q.current(), Some("song-0"));
        q.advance(AdvanceReason::UserSkip, &mut rng);
        assert_eq!(q.current(), Some("song-1"));
    }

    #[test]
    fn previous_restarts_after_threshold() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(3), 1, false, RepeatMode::Off, &mut rng);
        assert_eq!(q.previous(10), Previous::Restart);
        assert_eq!(q.current(), Some("song-1"));
        assert_eq!(q.previous(1), Previous::Moved);
        assert_eq!(q.current(), Some("song-0"));
        assert_eq!(q.previous(0), Previous::Restart, "no wrap without repeat-all");
        q.set_repeat(RepeatMode::All);
        assert_eq!(q.previous(0), Previous::Moved);
        assert_eq!(q.current(), Some("song-2"));
    }

    #[test]
    fn shuffle_keeps_current_and_is_a_permutation() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(10), 4, false, RepeatMode::Off, &mut rng);
        q.set_shuffle(true, &mut rng);
        assert_eq!(q.current(), Some("song-4"));
        assert_eq!(q.position(), 0);
        let mut order = q.stored_order();
        order.sort_unstable();
        assert_eq!(order, (0..10).collect::<Vec<_>>());
        assert_eq!(q.up_next(100).len(), 9);

        q.advance(AdvanceReason::UserSkip, &mut rng);
        let now = q.current().unwrap().to_owned();
        q.set_shuffle(false, &mut rng);
        assert_eq!(q.current(), Some(now.as_str()), "unshuffle keeps the current track");
        assert!(q.stored_order().is_empty());
    }

    #[test]
    fn from_parts_repairs_invalid_order() {
        let q = PlayQueue::from_parts(items(3), vec![0, 0, 1], 9, true, RepeatMode::Off);
        assert!(!q.shuffle());
        assert_eq!(q.position(), 2);
        assert_eq!(q.current(), Some("song-2"));
    }

    #[test]
    fn jump_and_replace() {
        let mut rng = rng();
        let mut q = PlayQueue::new(items(4), 0, true, RepeatMode::Off, &mut rng);
        assert!(q.jump_to(3));
        assert_eq!(q.current(), Some("song-3"));
        assert!(!q.jump_to(99));

        q.replace(vec!["song-9".into(), "song-3".into()], None, &mut rng);
        assert_eq!(q.current(), Some("song-3"), "current track survives replacement");
        assert!(q.shuffle());
        q.replace(vec!["x-1".into(), "x-2".into()], Some(1), &mut rng);
        assert_eq!(q.current(), Some("x-2"));
    }

    #[test]
    fn empty_queue_is_safe() {
        let mut rng = rng();
        let mut q = PlayQueue::new(Vec::new(), 0, true, RepeatMode::All, &mut rng);
        assert_eq!(q.current(), None);
        assert_eq!(q.advance(AdvanceReason::TrackEnded, &mut rng), Advance::Ended);
        assert_eq!(q.previous(0), Previous::Restart);
        assert!(q.up_next(3).is_empty());
    }
}
