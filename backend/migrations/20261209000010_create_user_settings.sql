CREATE TABLE user_settings (
    user_id            UUID PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
    audio_quality      TEXT NOT NULL DEFAULT 'auto'
                       CHECK (audio_quality IN ('auto', 'low', 'medium', 'high', 'very_high')),
    preferred_language TEXT NOT NULL DEFAULT 'English'
                       CHECK (preferred_language ~ '^[A-Za-z]+( [A-Za-z]+)*$' AND char_length(preferred_language) <= 50),
    explicit_content   BOOLEAN NOT NULL DEFAULT TRUE,
    autoplay           BOOLEAN NOT NULL DEFAULT TRUE,
    crossfade_seconds  INTEGER NOT NULL DEFAULT 0 CHECK (crossfade_seconds BETWEEN 0 AND 12),
    updated_at         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER user_settings_set_updated_at
    BEFORE UPDATE ON user_settings
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
