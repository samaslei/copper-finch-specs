-- Copper Finch forward migration v1.0.1 (applies on top of v1.0.0)
-- Target: Supabase PostgreSQL. Idempotent: safe to run more than once.
--
-- Why: newer Supabase projects do not grant table privileges automatically to
-- tables created through SQL. copper-finch-api uses the server-only secret
-- (service_role) key, which bypasses RLS but still needs table privileges;
-- without them every query fails with 42501 "permission denied for table".
-- Only service_role is granted here: clients reach data through the API, so
-- anon and authenticated stay without table privileges.

GRANT USAGE ON SCHEMA public TO service_role;

GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO service_role;

-- Tables and sequences added by later migrations get the same privileges.
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
    GRANT USAGE, SELECT ON SEQUENCES TO service_role;
