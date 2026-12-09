-- Distinct recently played entities (songs and the album/artist/playlist they were
-- played from). listening_history keeps every individual play.
CREATE TABLE recently_played (
    user_id        UUID NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    entity_type    TEXT NOT NULL CHECK (entity_type IN ('song', 'album', 'artist', 'playlist', 'chart')),
    entity_id      TEXT NOT NULL CHECK (char_length(entity_id) BETWEEN 1 AND 200),
    play_count     INTEGER NOT NULL DEFAULT 1 CHECK (play_count >= 1),
    last_played_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (user_id, entity_type, entity_id)
);

CREATE INDEX recently_played_user_last_idx ON recently_played (user_id, last_played_at DESC);
