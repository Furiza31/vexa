\set ON_ERROR_STOP on

\getenv db_user DB_USER
\getenv db_password DB_PASSWORD
\getenv db_name POSTGRES_DB

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_catalog.pg_roles WHERE rolname = :'db_user') THEN
    EXECUTE format(
      'ALTER ROLE %I WITH LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
      :'db_user',
      :'db_password'
    );
  ELSE
    EXECUTE format(
      'CREATE ROLE %I WITH LOGIN PASSWORD %L NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION NOBYPASSRLS',
      :'db_user',
      :'db_password'
    );
  END IF;
END
$$;

DO $$
BEGIN
  EXECUTE format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM PUBLIC', :'db_name');
  EXECUTE format('REVOKE ALL PRIVILEGES ON DATABASE %I FROM %I', :'db_name', :'db_user');
  EXECUTE format('REVOKE ALL PRIVILEGES ON SCHEMA public FROM PUBLIC');
  EXECUTE format('REVOKE ALL PRIVILEGES ON SCHEMA public FROM %I', :'db_user');
  EXECUTE format('GRANT CONNECT ON DATABASE %I TO %I', :'db_name', :'db_user');
  EXECUTE format('GRANT USAGE ON SCHEMA public TO %I', :'db_user');
END
$$;
