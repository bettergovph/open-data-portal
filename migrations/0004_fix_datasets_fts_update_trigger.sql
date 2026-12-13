-- Migration 0004: Fix the datasets_fts_update trigger
--
-- datasets_fts is an external-content FTS5 table (content=datasets). The old trigger
-- ran a plain UPDATE on it, which makes FTS5 read the *already updated* row from
-- `datasets` to find the old tokens to remove. They don't match the index, so any
-- change to name, description or tags fails with "database disk image is malformed".
--
-- The correct pattern is the FTS5 'delete' command with the OLD values, then an insert
-- of the NEW values. The trigger is also limited to the indexed columns so the
-- last_mod_ts trigger's follow-up UPDATE doesn't re-fire it with already-new values.

DROP TRIGGER IF EXISTS datasets_fts_update;

CREATE TRIGGER datasets_fts_update AFTER UPDATE OF name, description, tags ON datasets BEGIN
    INSERT INTO datasets_fts(datasets_fts, rowid, name, description, tags)
    VALUES ('delete', old.id, old.name, old.description, old.tags);
    INSERT INTO datasets_fts(rowid, name, description, tags)
    VALUES (new.id, new.name, new.description, new.tags);
END;
