//! Playlist persistence. Track positions are dense (0..n-1); every mutation that
//! touches positions runs inside a transaction holding a row lock on the
//! playlist (see `lock`), and relies on the DEFERRABLE unique constraint so
//! renumbering can happen in a single statement.

use sqlx::{PgExecutor, Postgres, Transaction};
use uuid::Uuid;

use crate::{
    models::playlist::{PlaylistChanges, PlaylistRecord, PlaylistTrackRecord},
    utils::PageRequest,
};

const SELECT: &str = "SELECT p.id, p.user_id, p.name, p.description, p.cover_image, p.is_public, \
     p.created_at, p.updated_at, \
     (SELECT COUNT(*) FROM playlist_tracks t WHERE t.playlist_id = p.id) AS track_count, \
     u.username AS owner_username \
     FROM playlists p JOIN users u ON u.id = p.user_id";

pub async fn create<'e>(
    db: impl PgExecutor<'e>,
    user_id: Uuid,
    name: &str,
    description: Option<&str>,
    cover_image: Option<&str>,
    is_public: bool,
) -> sqlx::Result<Uuid> {
    sqlx::query_scalar(
        "INSERT INTO playlists (user_id, name, description, cover_image, is_public) \
         VALUES ($1, $2, $3, $4, $5) RETURNING id",
    )
    .bind(user_id)
    .bind(name)
    .bind(description)
    .bind(cover_image)
    .bind(is_public)
    .fetch_one(db)
    .await
}

pub async fn find<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<Option<PlaylistRecord>> {
    sqlx::query_as::<_, PlaylistRecord>(&format!("{SELECT} WHERE p.id = $1")).bind(id).fetch_optional(db).await
}

pub async fn list_for_user(
    db: &sqlx::PgPool,
    user_id: Uuid,
    page: PageRequest,
) -> sqlx::Result<(Vec<PlaylistRecord>, i64)> {
    let items = sqlx::query_as::<_, PlaylistRecord>(&format!(
        "{SELECT} WHERE p.user_id = $1 ORDER BY p.updated_at DESC, p.id LIMIT $2 OFFSET $3"
    ))
    .bind(user_id)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await?;
    let total =
        sqlx::query_scalar("SELECT COUNT(*) FROM playlists WHERE user_id = $1").bind(user_id).fetch_one(db).await?;
    Ok((items, total))
}

/// Locks the playlist row and returns `(owner_id, is_public)`.
pub async fn lock(tx: &mut Transaction<'_, Postgres>, id: Uuid) -> sqlx::Result<Option<(Uuid, bool)>> {
    sqlx::query_as::<_, (Uuid, bool)>("SELECT user_id, is_public FROM playlists WHERE id = $1 FOR UPDATE")
        .bind(id)
        .fetch_optional(&mut **tx)
        .await
}

pub async fn update(tx: &mut Transaction<'_, Postgres>, id: Uuid, changes: &PlaylistChanges) -> sqlx::Result<()> {
    sqlx::query(
        "UPDATE playlists SET \
            name        = COALESCE($2, name), \
            description = CASE WHEN $3 THEN $4 ELSE description END, \
            cover_image = CASE WHEN $5 THEN $6 ELSE cover_image END, \
            is_public   = COALESCE($7, is_public) \
         WHERE id = $1",
    )
    .bind(id)
    .bind(changes.name.as_deref())
    .bind(changes.description.is_some())
    .bind(changes.description.clone().flatten())
    .bind(changes.cover_image.is_some())
    .bind(changes.cover_image.clone().flatten())
    .bind(changes.is_public)
    .execute(&mut **tx)
    .await?;
    Ok(())
}

pub async fn delete<'e>(db: impl PgExecutor<'e>, id: Uuid, user_id: Uuid) -> sqlx::Result<bool> {
    let result =
        sqlx::query("DELETE FROM playlists WHERE id = $1 AND user_id = $2").bind(id).bind(user_id).execute(db).await?;
    Ok(result.rows_affected() > 0)
}

pub async fn touch(tx: &mut Transaction<'_, Postgres>, id: Uuid) -> sqlx::Result<()> {
    sqlx::query("UPDATE playlists SET updated_at = now() WHERE id = $1").bind(id).execute(&mut **tx).await?;
    Ok(())
}

pub async fn tracks(db: &sqlx::PgPool, id: Uuid, page: PageRequest) -> sqlx::Result<Vec<PlaylistTrackRecord>> {
    sqlx::query_as::<_, PlaylistTrackRecord>(
        "SELECT song_seokey, position, added_at FROM playlist_tracks \
         WHERE playlist_id = $1 ORDER BY position LIMIT $2 OFFSET $3",
    )
    .bind(id)
    .bind(page.limit())
    .bind(page.offset())
    .fetch_all(db)
    .await
}

pub async fn ordered_keys(tx: &mut Transaction<'_, Postgres>, id: Uuid) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar("SELECT song_seokey FROM playlist_tracks WHERE playlist_id = $1 ORDER BY position")
        .bind(id)
        .fetch_all(&mut **tx)
        .await
}

pub async fn count<'e>(db: impl PgExecutor<'e>, id: Uuid) -> sqlx::Result<i64> {
    sqlx::query_scalar("SELECT COUNT(*) FROM playlist_tracks WHERE playlist_id = $1").bind(id).fetch_one(db).await
}

pub async fn existing_keys(tx: &mut Transaction<'_, Postgres>, id: Uuid, keys: &[String]) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar("SELECT song_seokey FROM playlist_tracks WHERE playlist_id = $1 AND song_seokey = ANY($2)")
        .bind(id)
        .bind(keys)
        .fetch_all(&mut **tx)
        .await
}

/// Inserts `keys` starting at `position`, shifting later tracks down.
pub async fn insert_at(
    tx: &mut Transaction<'_, Postgres>,
    id: Uuid,
    keys: &[String],
    position: i32,
) -> sqlx::Result<()> {
    if keys.is_empty() {
        return Ok(());
    }
    sqlx::query("UPDATE playlist_tracks SET position = position + $3 WHERE playlist_id = $1 AND position >= $2")
        .bind(id)
        .bind(position)
        .bind(keys.len() as i32)
        .execute(&mut **tx)
        .await?;
    sqlx::query(
        "INSERT INTO playlist_tracks (playlist_id, song_seokey, position) \
         SELECT $1, key, $3 + (ord - 1)::int FROM unnest($2::text[]) WITH ORDINALITY AS k(key, ord)",
    )
    .bind(id)
    .bind(keys)
    .bind(position)
    .execute(&mut **tx)
    .await?;
    Ok(())
}

/// Removes a track and closes the gap. Returns false if it was not present.
pub async fn remove(tx: &mut Transaction<'_, Postgres>, id: Uuid, key: &str) -> sqlx::Result<bool> {
    let removed: Option<i32> = sqlx::query_scalar(
        "DELETE FROM playlist_tracks WHERE playlist_id = $1 AND song_seokey = $2 RETURNING position",
    )
    .bind(id)
    .bind(key)
    .fetch_optional(&mut **tx)
    .await?;
    let Some(position) = removed else {
        return Ok(false);
    };
    sqlx::query("UPDATE playlist_tracks SET position = position - 1 WHERE playlist_id = $1 AND position > $2")
        .bind(id)
        .bind(position)
        .execute(&mut **tx)
        .await?;
    Ok(true)
}

/// Rewrites positions to follow `ordered` (which must be a permutation of the
/// playlist's current tracks).
pub async fn set_order(tx: &mut Transaction<'_, Postgres>, id: Uuid, ordered: &[String]) -> sqlx::Result<()> {
    sqlx::query(
        "UPDATE playlist_tracks t SET position = (o.ord - 1)::int \
         FROM unnest($2::text[]) WITH ORDINALITY AS o(key, ord) \
         WHERE t.playlist_id = $1 AND t.song_seokey = o.key",
    )
    .bind(id)
    .bind(ordered)
    .execute(&mut **tx)
    .await?;
    Ok(())
}

/// First track keys, used to derive playlist artwork.
pub async fn first_keys<'e>(db: impl PgExecutor<'e>, id: Uuid, limit: i64) -> sqlx::Result<Vec<String>> {
    sqlx::query_scalar("SELECT song_seokey FROM playlist_tracks WHERE playlist_id = $1 ORDER BY position LIMIT $2")
        .bind(id)
        .bind(limit)
        .fetch_all(db)
        .await
}

pub async fn names<'e>(db: impl PgExecutor<'e>, ids: &[Uuid]) -> sqlx::Result<Vec<(Uuid, String, Uuid, bool)>> {
    sqlx::query_as("SELECT id, name, user_id, is_public FROM playlists WHERE id = ANY($1)")
        .bind(ids)
        .fetch_all(db)
        .await
}
