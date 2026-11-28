-- =============================================================================
-- 2026-11-28: direct external stream links (iframe) per match
--
-- The dashboard's "البث المباشر" box now has two sources:
--   قناة FFmpeg / R2   -> channel / r2_slug (unchanged)
--   رابط مباشر (Iframe) -> embed_url: any https:// page, rendered on the match page as
--                          <iframe src="embed_url">. The external host carries all the traffic.
-- A row uses one or the other: the dashboard clears the other source on save.
--
-- anon (the Worker) needs to read the new column. The Worker still works before this runs
-- (it falls back to channel / r2_slug only), but iframe links reach the site only after it.
--
-- Run once in Supabase: SQL Editor > New query > paste > Run. Safe to run again.
-- =============================================================================

alter table public.match_settings add column if not exists embed_url text;

alter table public.match_settings drop constraint if exists match_settings_embed_url_check;
alter table public.match_settings add constraint match_settings_embed_url_check
  check (embed_url is null or (char_length(embed_url) <= 2048 and embed_url ~ '^https://[^[:space:]"''<>`]+$'));

grant select (match_id, is_visible, channel, r2_slug, embed_url) on public.match_settings to anon;

-- Check (should list match_id, is_visible, channel, r2_slug and embed_url for anon):
--   select grantee, column_name, privilege_type from information_schema.column_privileges
--    where table_name = 'match_settings' and grantee = 'anon';
