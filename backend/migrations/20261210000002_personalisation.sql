-- Music preferences, the learned taste profile and recommendation records.

-- Preferences chosen during onboarding (favourite artists are `follows`).
CREATE TABLE user_preferences (
    user_id                 UUID PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    languages               TEXT[] NOT NULL DEFAULT '{}' CHECK (cardinality(languages) <= 20),
    genres                  TEXT[] NOT NULL DEFAULT '{}' CHECK (cardinality(genres) <= 30),
    onboarding_completed_at TIMESTAMPTZ,
    -- Client's offset from UTC, used for time-of-day listening patterns.
    utc_offset_minutes      SMALLINT CHECK (utc_offset_minutes BETWEEN -720 AND 840),
    -- Bumped by signals that should change recommendations; part of the
    -- personalised home cache key, so a bump invalidates it.
    taste_version           INTEGER NOT NULL DEFAULT 0,
    -- Plays recorded since the last bump (plays bump the version every few).
    pending_plays           INTEGER NOT NULL DEFAULT 0,
    created_at              TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at              TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER user_preferences_set_updated_at
    BEFORE UPDATE ON user_preferences
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Accounts that existed before onboarding are treated as onboarded; their
-- preferred language seeds the language preference.
INSERT INTO user_preferences (user_id, languages, onboarding_completed_at)
SELECT u.id, ARRAY[COALESCE(s.preferred_language, 'English')], now()
FROM users u
LEFT JOIN user_settings s ON s.user_id = u.id;

-- Learned affinities. `score` decays with a 30-day half-life: it is stored
-- as of `updated_at` and every update first decays the old value, so a
-- signal costs one upsert and nothing is ever recomputed from scratch.
CREATE TABLE user_taste (
    user_id    UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    dimension  TEXT NOT NULL CHECK (dimension IN ('artist', 'genre', 'language', 'daypart', 'song')),
    key        TEXT NOT NULL CHECK (char_length(key) BETWEEN 1 AND 200),
    label      TEXT CHECK (label IS NULL OR char_length(label) <= 200),
    score      DOUBLE PRECISION NOT NULL DEFAULT 0,
    positive   INTEGER NOT NULL DEFAULT 0 CHECK (positive >= 0),
    negative   INTEGER NOT NULL DEFAULT 0 CHECK (negative >= 0),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, dimension, key)
);

CREATE INDEX user_taste_rank_idx ON user_taste (user_id, dimension, score DESC);

-- Explicit "not interested" feedback; these songs are never recommended.
CREATE TABLE recommendation_feedback (
    user_id     UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    song_seokey TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    feedback    TEXT NOT NULL CHECK (feedback IN ('dislike')),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, song_seokey)
);

-- What was recommended, why, and what the listener did with it. One row per
-- song: a later recommendation of the same song updates it.
CREATE TABLE recommendations (
    user_id       UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    song_seokey   TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    section       TEXT NOT NULL CHECK (char_length(section) BETWEEN 1 AND 64),
    reason        TEXT NOT NULL CHECK (char_length(reason) BETWEEN 1 AND 200),
    score         DOUBLE PRECISION NOT NULL,
    impressions   INTEGER NOT NULL DEFAULT 1 CHECK (impressions >= 1),
    status        TEXT NOT NULL DEFAULT 'shown'
                  CHECK (status IN ('shown', 'played', 'completed', 'skipped', 'liked', 'dismissed')),
    generated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    interacted_at TIMESTAMPTZ,
    PRIMARY KEY (user_id, song_seokey)
);

CREATE INDEX recommendations_user_generated_idx ON recommendations (user_id, generated_at DESC);

-- Item-to-item neighbours from anonymised co-listening. A pair is stored only
-- when enough distinct listeners share it (RECS_CF_MIN_LISTENERS), and the
-- table holds no user ids.
CREATE TABLE song_neighbors (
    song_seokey     TEXT NOT NULL,
    neighbor_seokey TEXT NOT NULL,
    listeners       INTEGER NOT NULL CHECK (listeners >= 1),
    score           DOUBLE PRECISION NOT NULL,
    computed_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (song_seokey, neighbor_seokey)
);

-- Richer play records: whether the listener skipped, and where the play
-- started (the playback context type).
ALTER TABLE listening_history
    ADD COLUMN skipped BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN source  TEXT CHECK (source IS NULL OR char_length(source) <= 32);

CREATE INDEX listening_history_positive_idx ON listening_history (played_at DESC)
    WHERE completed AND NOT skipped;

-- Plays started from a recommendation shelf.
ALTER TABLE playback_sessions DROP CONSTRAINT playback_sessions_context_type_check;
ALTER TABLE playback_sessions ADD CONSTRAINT playback_sessions_context_type_check
    CHECK (context_type IS NULL OR context_type IN
           ('album', 'artist', 'playlist', 'chart', 'search', 'library', 'recommendation'));
