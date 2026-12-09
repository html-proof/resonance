CREATE TABLE listening_history (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id          UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    song_seokey      TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    session_id       UUID,
    played_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
    progress_seconds INTEGER NOT NULL DEFAULT 0 CHECK (progress_seconds >= 0),
    duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
    completed        BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX listening_history_user_played_idx ON listening_history (user_id, played_at DESC);
