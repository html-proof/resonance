CREATE TABLE user_profiles (
    user_id      UUID PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    display_name TEXT CHECK (display_name IS NULL OR char_length(display_name) <= 64),
    bio          TEXT CHECK (bio IS NULL OR char_length(bio) <= 300),
    avatar_url   TEXT CHECK (avatar_url IS NULL OR char_length(avatar_url) <= 2048),
    country      TEXT CHECK (country IS NULL OR country ~ '^[A-Z]{2}$'),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER user_profiles_set_updated_at
    BEFORE UPDATE ON user_profiles
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
