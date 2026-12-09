-- Tracks reference the provider catalogue by seokey; no catalogue data is copied.
-- The position constraint is DEFERRABLE so reorder/remove can renumber rows in a
-- single statement inside a transaction.
CREATE TABLE playlist_tracks (
    playlist_id UUID NOT NULL REFERENCES playlists (id) ON DELETE CASCADE,
    song_seokey TEXT NOT NULL CHECK (song_seokey ~ '^[a-z0-9-]{1,200}$'),
    position    INTEGER NOT NULL CHECK (position >= 0),
    added_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (playlist_id, song_seokey),
    CONSTRAINT playlist_tracks_position_key UNIQUE (playlist_id, position) DEFERRABLE INITIALLY IMMEDIATE
);
