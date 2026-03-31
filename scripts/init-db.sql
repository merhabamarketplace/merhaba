-- Merhaba: Initial database setup
-- Runs automatically on first Docker Compose start

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";   -- for full-text search

-- Confirm
SELECT 'Merhaba DB initialized' AS status;
