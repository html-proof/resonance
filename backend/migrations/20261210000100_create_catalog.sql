-- Server-owned music catalogue.
--
-- The catalogue sync job (`services::catalog_sync`) fills these tables from the
-- provider and keeps them fresh. Discovery, onboarding and recommendations read
-- from here, so a language, artist or genre added to the catalogue reaches every
-- client without an app release.

CREATE TABLE catalog_languages (
    id             TEXT PRIMARY KEY CHECK (id ~ '^[a-z0-9]+(-[a-z0-9]+)*$' AND char_length(id) <= 50),
    -- Display name.
    name           TEXT NOT NULL CHECK (name ~ '^[A-Za-z]+( [A-Za-z]+)*$' AND char_length(name) <= 50),
    -- Exact spelling the provider expects (its language filters are case-sensitive).
    provider_name  TEXT NOT NULL CHECK (provider_name ~ '^[A-Za-z]+( [A-Za-z]+)*$' AND char_length(provider_name) <= 50),
    native_name    TEXT CHECK (native_name IS NULL OR char_length(native_name) BETWEEN 1 AND 50),
    -- Optional operator-chosen artwork; otherwise the most popular track's artwork is used.
    image_url      TEXT CHECK (image_url IS NULL OR (char_length(image_url) <= 2048 AND image_url LIKE 'https://%')),
    track_count    INTEGER NOT NULL DEFAULT 0 CHECK (track_count >= 0),
    artist_count   INTEGER NOT NULL DEFAULT 0 CHECK (artist_count >= 0),
    -- Lower sorts first; ties are ordered by catalogue size.
    sort_order     INTEGER NOT NULL DEFAULT 0,
    -- Operators hide a language by clearing `is_active`, and stop syncing it by clearing `sync_enabled`.
    is_active      BOOLEAN NOT NULL DEFAULT TRUE,
    sync_enabled   BOOLEAN NOT NULL DEFAULT TRUE,
    source         TEXT NOT NULL DEFAULT 'discovered' CHECK (source IN ('seed', 'chart', 'discovered', 'manual')),
    last_synced_at TIMESTAMPTZ,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER catalog_languages_set_updated_at
    BEFORE UPDATE ON catalog_languages
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TABLE catalog_genres (
    id          TEXT PRIMARY KEY CHECK (id ~ '^[a-z0-9]+(-[a-z0-9]+)*$' AND char_length(id) <= 60),
    name        TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 60),
    track_count INTEGER NOT NULL DEFAULT 0 CHECK (track_count >= 0),
    is_active   BOOLEAN NOT NULL DEFAULT TRUE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER catalog_genres_set_updated_at
    BEFORE UPDATE ON catalog_genres
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TABLE catalog_artists (
    seokey               TEXT PRIMARY KEY CHECK (seokey ~ '^[a-z0-9-]{1,200}$'),
    provider_id          TEXT CHECK (provider_id IS NULL OR provider_id ~ '^[0-9]{1,20}$'),
    name                 TEXT NOT NULL CHECK (char_length(name) BETWEEN 1 AND 200),
    image_small          TEXT CHECK (image_small IS NULL OR image_small LIKE 'https://%'),
    image_medium         TEXT CHECK (image_medium IS NULL OR image_medium LIKE 'https://%'),
    image_large          TEXT CHECK (image_large IS NULL OR image_large LIKE 'https://%'),
    provider_song_count  INTEGER CHECK (provider_song_count IS NULL OR provider_song_count >= 0),
    provider_album_count INTEGER CHECK (provider_album_count IS NULL OR provider_album_count >= 0),
    favorite_count       BIGINT CHECK (favorite_count IS NULL OR favorite_count >= 0),
    provider_url         TEXT,
    -- Aggregates recomputed after each sync.
    track_count          INTEGER NOT NULL DEFAULT 0 CHECK (track_count >= 0),
    popularity           DOUBLE PRECISION NOT NULL DEFAULT 0,
    trending_score       DOUBLE PRECISION NOT NULL DEFAULT 0,
    is_available         BOOLEAN NOT NULL DEFAULT TRUE,
    details_synced_at    TIMESTAMPTZ,
    similar_synced_at    TIMESTAMPTZ,
    last_seen_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX catalog_artists_popularity_idx ON catalog_artists (popularity DESC, seokey) WHERE is_available;

CREATE TRIGGER catalog_artists_set_updated_at
    BEFORE UPDATE ON catalog_artists
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TABLE catalog_tracks (
    seokey           TEXT PRIMARY KEY CHECK (seokey ~ '^[a-z0-9-]{1,200}$'),
    provider_id      TEXT,
    title            TEXT NOT NULL,
    language_id      TEXT REFERENCES catalog_languages (id) ON DELETE SET NULL,
    album_seokey     TEXT,
    duration_seconds INTEGER CHECK (duration_seconds IS NULL OR duration_seconds >= 0),
    release_date     DATE,
    is_explicit      BOOLEAN NOT NULL DEFAULT FALSE,
    popularity       DOUBLE PRECISION NOT NULL DEFAULT 0,
    -- The normalised `Song` returned to clients, so recommendations need no provider call.
    song             JSONB NOT NULL,
    is_available     BOOLEAN NOT NULL DEFAULT TRUE,
    first_seen_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_seen_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    -- Last time the provider confirmed the track still exists.
    checked_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    -- Consecutive availability checks the provider answered "not found". The
    -- provider reports CDN blocks the same way, so one miss never hides a track.
    missing_checks   SMALLINT NOT NULL DEFAULT 0 CHECK (missing_checks >= 0),
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX catalog_tracks_language_idx ON catalog_tracks (language_id, popularity DESC) WHERE is_available;
CREATE INDEX catalog_tracks_checked_idx ON catalog_tracks (checked_at) WHERE is_available;
CREATE INDEX catalog_tracks_missing_idx ON catalog_tracks (seokey) WHERE is_available AND missing_checks > 0;

CREATE TRIGGER catalog_tracks_set_updated_at
    BEFORE UPDATE ON catalog_tracks
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TABLE catalog_track_artists (
    track_seokey  TEXT NOT NULL REFERENCES catalog_tracks (seokey) ON DELETE CASCADE,
    artist_seokey TEXT NOT NULL REFERENCES catalog_artists (seokey) ON DELETE CASCADE,
    position      SMALLINT NOT NULL DEFAULT 0,
    PRIMARY KEY (track_seokey, artist_seokey)
);

CREATE INDEX catalog_track_artists_artist_idx ON catalog_track_artists (artist_seokey);

CREATE TABLE catalog_track_genres (
    track_seokey TEXT NOT NULL REFERENCES catalog_tracks (seokey) ON DELETE CASCADE,
    genre_id     TEXT NOT NULL REFERENCES catalog_genres (id) ON DELETE CASCADE,
    PRIMARY KEY (track_seokey, genre_id)
);

CREATE INDEX catalog_track_genres_genre_idx ON catalog_track_genres (genre_id);

CREATE TABLE catalog_albums (
    seokey        TEXT PRIMARY KEY CHECK (seokey ~ '^[a-z0-9-]{1,200}$'),
    provider_id   TEXT,
    title         TEXT NOT NULL,
    language_id   TEXT REFERENCES catalog_languages (id) ON DELETE SET NULL,
    artist_seokey TEXT REFERENCES catalog_artists (seokey) ON DELETE SET NULL,
    release_date  DATE,
    popularity    DOUBLE PRECISION NOT NULL DEFAULT 0,
    -- The normalised `Album` summary returned to clients.
    album         JSONB NOT NULL,
    is_available  BOOLEAN NOT NULL DEFAULT TRUE,
    last_seen_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX catalog_albums_language_release_idx ON catalog_albums (language_id, release_date DESC) WHERE is_available;

CREATE TRIGGER catalog_albums_set_updated_at
    BEFORE UPDATE ON catalog_albums
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Provider trending lists, replaced per language on every sync.
CREATE TABLE catalog_trending (
    language_id  TEXT NOT NULL REFERENCES catalog_languages (id) ON DELETE CASCADE,
    track_seokey TEXT NOT NULL REFERENCES catalog_tracks (seokey) ON DELETE CASCADE,
    rank         INTEGER NOT NULL CHECK (rank >= 1),
    synced_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (language_id, track_seokey)
);

CREATE INDEX catalog_trending_track_idx ON catalog_trending (track_seokey);

-- Provider "similar artists" edges, used as catalogue similarity.
CREATE TABLE catalog_artist_similar (
    artist_seokey  TEXT NOT NULL REFERENCES catalog_artists (seokey) ON DELETE CASCADE,
    similar_seokey TEXT NOT NULL REFERENCES catalog_artists (seokey) ON DELETE CASCADE,
    rank           INTEGER NOT NULL CHECK (rank >= 1),
    PRIMARY KEY (artist_seokey, similar_seokey),
    CHECK (artist_seokey <> similar_seokey)
);

-- Derived from tracks after each sync (see repositories::catalog::refresh_aggregates).
CREATE TABLE catalog_artist_languages (
    artist_seokey TEXT NOT NULL REFERENCES catalog_artists (seokey) ON DELETE CASCADE,
    language_id   TEXT NOT NULL REFERENCES catalog_languages (id) ON DELETE CASCADE,
    track_count   INTEGER NOT NULL CHECK (track_count >= 0),
    PRIMARY KEY (artist_seokey, language_id)
);

CREATE INDEX catalog_artist_languages_language_idx ON catalog_artist_languages (language_id);

CREATE TABLE catalog_artist_genres (
    artist_seokey TEXT NOT NULL REFERENCES catalog_artists (seokey) ON DELETE CASCADE,
    genre_id      TEXT NOT NULL REFERENCES catalog_genres (id) ON DELETE CASCADE,
    track_count   INTEGER NOT NULL CHECK (track_count >= 0),
    PRIMARY KEY (artist_seokey, genre_id)
);

CREATE INDEX catalog_artist_genres_genre_idx ON catalog_artist_genres (genre_id);

CREATE TABLE catalog_sync_runs (
    id          BIGSERIAL PRIMARY KEY,
    started_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    finished_at TIMESTAMPTZ,
    status      TEXT NOT NULL DEFAULT 'running' CHECK (status IN ('running', 'succeeded', 'partial', 'failed')),
    stats       JSONB NOT NULL DEFAULT '{}'::jsonb,
    errors      JSONB NOT NULL DEFAULT '[]'::jsonb
);
