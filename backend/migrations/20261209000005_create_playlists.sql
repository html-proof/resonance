CREATE TABLE playlists (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id     UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    name        TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 100),
    description TEXT CHECK (description IS NULL OR char_length(description) <= 300),
    cover_image TEXT CHECK (cover_image IS NULL OR char_length(cover_image) <= 2048),
    is_public   BOOLEAN NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX playlists_user_id_idx ON playlists (user_id, updated_at DESC);
CREATE INDEX playlists_public_idx ON playlists (updated_at DESC) WHERE is_public;

CREATE TRIGGER playlists_set_updated_at
    BEFORE UPDATE ON playlists
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
