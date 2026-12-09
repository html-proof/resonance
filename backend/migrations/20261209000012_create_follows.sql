-- Followed provider artists, referenced by seokey.
CREATE TABLE follows (
    user_id       UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    artist_seokey TEXT NOT NULL CHECK (artist_seokey ~ '^[a-z0-9-]{1,200}$'),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, artist_seokey)
);

CREATE INDEX follows_user_created_idx ON follows (user_id, created_at DESC);
