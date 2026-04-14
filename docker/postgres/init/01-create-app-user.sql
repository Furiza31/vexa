\set ON_ERROR_STOP on

\getenv db_user DB_USER
\getenv db_password DB_PASSWORD
\getenv db_name POSTGRES_DB

SELECT CASE
  WHEN EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = :'db_user') THEN 1
  ELSE 0
END AS role_exists \gset

\if :role_exists
SELECT format(
  'ALTER ROLE %I WITH LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
  :'db_user',
  :'db_password'
) \gexec
\else
SELECT format(
  'CREATE ROLE %I WITH LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
  :'db_user',
  :'db_password'
) \gexec
\endif

SELECT format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM PUBLIC', :'db_name') \gexec
SELECT format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM %I', :'db_name', :'db_user') \gexec
REVOKE ALL PRIVILEGES ON SCHEMA public FROM PUBLIC;
SELECT format('REVOKE ALL PRIVILEGES ON SCHEMA public FROM %I', :'db_user') \gexec
SELECT format('GRANT CONNECT ON DATABASE %I TO %I', :'db_name', :'db_user') \gexec
SELECT format('GRANT USAGE ON SCHEMA public TO %I', :'db_user') \gexec
