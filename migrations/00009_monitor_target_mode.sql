-- +goose Up
-- Monitors pin the access mode chosen at setup: the global DNS/IP switch
-- changes how links open, not what an existing monitor checks.
-- '' = follow the global switch (legacy behavior).
ALTER TABLE monitors ADD COLUMN target_mode TEXT NOT NULL DEFAULT '' CHECK (target_mode IN ('','dns','direct'));
-- Pin existing monitors to whatever they check today.
UPDATE monitors SET target_mode =
    CASE WHEN (SELECT value FROM settings WHERE key = 'access_mode') = '"direct"' THEN 'direct' ELSE 'dns' END;

-- +goose Down
ALTER TABLE monitors DROP COLUMN target_mode;
