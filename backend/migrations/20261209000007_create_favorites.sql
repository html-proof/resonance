CREATE TABLE favorites (
    user_id     UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    song_seokey TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, song_seokey)
);

CREATE INDEX favorites_user_created_idx ON favorites (user_id, created_at DESC);
