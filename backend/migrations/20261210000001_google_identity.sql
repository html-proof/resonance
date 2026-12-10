-- Google sign-in through Firebase Authentication.
--
-- The Firebase UID is the permanent identity of an account. Email and display
-- name are profile data only: they can change on the Google side and are never
-- used to look an account up, except once to link an account created before
-- Google sign-in existed (see services::auth::google_sign_in).
ALTER TABLE users
    ADD COLUMN firebase_uid  TEXT CHECK (firebase_uid IS NULL OR char_length(firebase_uid) BETWEEN 1 AND 128),
    ADD COLUMN last_login_at TIMESTAMPTZ,
    -- Password sign-in was removed; existing hashes are cleared when the
    -- account is linked to Google.
    ALTER COLUMN password_hash DROP NOT NULL;

CREATE UNIQUE INDEX users_firebase_uid_key ON users (firebase_uid) WHERE firebase_uid IS NOT NULL;

-- Two Firebase accounts may share an address (for example after a Google
-- account is deleted and recreated), so email is no longer unique.
DROP INDEX users_email_lower_key;
CREATE INDEX users_email_lower_idx ON users (lower(email));
