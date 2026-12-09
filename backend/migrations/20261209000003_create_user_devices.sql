-- A device is created per sign-in and links refresh tokens and playback sessions.
CREATE TABLE user_devices (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id      UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    device_name  TEXT NOT NULL CHECK (char_length(device_name) BETWEEN 1 AND 100),
    platform     TEXT NOT NULL CHECK (platform IN ('web', 'android', 'ios', 'other')),
    user_agent   TEXT CHECK (user_agent IS NULL OR char_length(user_agent) <= 512),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX user_devices_user_id_idx ON user_devices (user_id, last_seen_at DESC);
