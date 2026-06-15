-- Sprint 2: dual-identity users (email for web/OAuth, username for mobile)
-- email is now optional; username is now optional.
-- ddl-auto: update cannot loosen NOT NULL constraints — run this once manually.

ALTER TABLE users MODIFY COLUMN email VARCHAR(255) NULL;
ALTER TABLE users MODIFY COLUMN username VARCHAR(50) NULL;

-- Add columns if upgrading from a schema that predates Sprint 2
ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar_url VARCHAR(500) NULL;
