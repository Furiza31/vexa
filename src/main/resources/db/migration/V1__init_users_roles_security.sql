-- ============================================
-- V1__init_users_roles_security.sql
-- ============================================

-- --------------------------------------------
-- 1. Tables
-- --------------------------------------------

CREATE TABLE users (
                       id BIGSERIAL PRIMARY KEY,
                       username VARCHAR(50) NOT NULL,
                       email VARCHAR(255) NOT NULL,
                       password_hash VARCHAR(255) NOT NULL,
                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       deleted_at TIMESTAMP NULL
);

CREATE TABLE roles (
                       id BIGSERIAL PRIMARY KEY,
                       name VARCHAR(50) NOT NULL,
                       description VARCHAR(255),
                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_roles (
                            user_id BIGINT NOT NULL,
                            role_id BIGINT NOT NULL,
                            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            PRIMARY KEY (user_id, role_id),
                            CONSTRAINT fk_user_roles_user
                                FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
                            CONSTRAINT fk_user_roles_role
                                FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
);

-- --------------------------------------------
-- 2. Constraints and indexes
-- --------------------------------------------

CREATE UNIQUE INDEX uq_users_email_lower_active
    ON users (LOWER(email))
    WHERE deleted_at IS NULL;

ALTER TABLE roles
    ADD CONSTRAINT uq_roles_name UNIQUE (name);

CREATE INDEX idx_users_deleted_at ON users(deleted_at);
CREATE INDEX idx_user_roles_role_id ON user_roles(role_id);
CREATE INDEX idx_roles_name ON roles(name);

-- --------------------------------------------
-- 3. Trigger updated_at
-- --------------------------------------------

CREATE OR REPLACE FUNCTION set_updated_at()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE OR REPLACE TRIGGER trg_roles_set_updated_at
    BEFORE UPDATE ON roles
    FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- --------------------------------------------
-- 4. Fixed roles
-- --------------------------------------------

INSERT INTO roles (name, description)
VALUES
    ('USER', 'Standard application user'),
    ('ADMIN', 'Administrator');

-- --------------------------------------------
-- 5. View v_users
-- --------------------------------------------

CREATE OR REPLACE VIEW v_users AS
SELECT
    u.id,
    u.username,
    u.email,
    u.password_hash,
    COALESCE(STRING_AGG(r.name, ',' ORDER BY r.name), '') AS roles,
    u.created_at,
    u.updated_at
FROM users u
         LEFT JOIN user_roles ur
                   ON ur.user_id = u.id
         LEFT JOIN roles r
                   ON r.id = ur.role_id
WHERE u.deleted_at IS NULL
GROUP BY
    u.id,
    u.username,
    u.email,
    u.password_hash,
    u.created_at,
    u.updated_at;

-- --------------------------------------------
-- 6. Procedures
--    0 = success
--    400 = validation error
--    404 = not found
--    409 = conflict
--    500 = internal error
-- --------------------------------------------

CREATE OR REPLACE PROCEDURE app_create_user(
    IN p_username VARCHAR,
    IN p_email VARCHAR,
    IN p_password_hash VARCHAR,
    OUT o_status_code INT,
    OUT o_status_message VARCHAR,
    OUT o_user_id BIGINT
)
    LANGUAGE plpgsql
    SECURITY DEFINER
AS $$
BEGIN
    o_status_code := 0;
    o_status_message := 'user created';
    o_user_id := NULL;

    IF p_username IS NULL OR BTRIM(p_username) = '' THEN
        o_status_code := 400;
        o_status_message := 'username is required';
        RETURN;
    END IF;

    IF p_email IS NULL OR BTRIM(p_email) = '' THEN
        o_status_code := 400;
        o_status_message := 'email is required';
        RETURN;
    END IF;

    IF p_password_hash IS NULL OR BTRIM(p_password_hash) = '' THEN
        o_status_code := 400;
        o_status_message := 'password_hash is required';
        RETURN;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM users
        WHERE LOWER(email) = LOWER(p_email)
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 409;
        o_status_message := 'email already exists';
        RETURN;
    END IF;

    INSERT INTO users (username, email, password_hash)
    VALUES (p_username, p_email, p_password_hash)
    RETURNING id INTO o_user_id;

EXCEPTION
    WHEN OTHERS THEN
        o_status_code := 500;
        o_status_message := SQLERRM;
        o_user_id := NULL;
END;
$$;

CREATE OR REPLACE PROCEDURE app_update_user(
    IN p_user_id BIGINT,
    IN p_username VARCHAR,
    IN p_email VARCHAR,
    IN p_password_hash VARCHAR,
    OUT o_status_code INT,
    OUT o_status_message VARCHAR
)
    LANGUAGE plpgsql
    SECURITY DEFINER
AS $$
BEGIN
    o_status_code := 0;
    o_status_message := 'user updated';

    IF p_user_id IS NULL THEN
        o_status_code := 400;
        o_status_message := 'user_id is required';
        RETURN;
    END IF;

    IF p_username IS NULL OR BTRIM(p_username) = '' THEN
        o_status_code := 400;
        o_status_message := 'username is required';
        RETURN;
    END IF;

    IF p_email IS NULL OR BTRIM(p_email) = '' THEN
        o_status_code := 400;
        o_status_message := 'email is required';
        RETURN;
    END IF;

    IF p_password_hash IS NULL OR BTRIM(p_password_hash) = '' THEN
        o_status_code := 400;
        o_status_message := 'password_hash is required';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE id = p_user_id
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 404;
        o_status_message := 'user not found';
        RETURN;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM users
        WHERE LOWER(email) = LOWER(p_email)
          AND id <> p_user_id
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 409;
        o_status_message := 'email already exists';
        RETURN;
    END IF;

    UPDATE users
    SET
        username = p_username,
        email = p_email,
        password_hash = p_password_hash
    WHERE id = p_user_id
      AND deleted_at IS NULL;

EXCEPTION
    WHEN OTHERS THEN
        o_status_code := 500;
        o_status_message := SQLERRM;
END;
$$;

CREATE OR REPLACE PROCEDURE app_delete_user(
    IN p_user_id BIGINT,
    OUT o_status_code INT,
    OUT o_status_message VARCHAR
)
    LANGUAGE plpgsql
    SECURITY DEFINER
AS $$
BEGIN
    o_status_code := 0;
    o_status_message := 'user deleted';

    IF p_user_id IS NULL THEN
        o_status_code := 400;
        o_status_message := 'user_id is required';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE id = p_user_id
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 404;
        o_status_message := 'user not found';
        RETURN;
    END IF;

    UPDATE users
    SET deleted_at = CURRENT_TIMESTAMP
    WHERE id = p_user_id
      AND deleted_at IS NULL;

EXCEPTION
    WHEN OTHERS THEN
        o_status_code := 500;
        o_status_message := SQLERRM;
END;
$$;

CREATE OR REPLACE PROCEDURE app_add_role_to_user(
    IN p_user_id BIGINT,
    IN p_role_name VARCHAR,
    OUT o_status_code INT,
    OUT o_status_message VARCHAR
)
    LANGUAGE plpgsql
    SECURITY DEFINER
AS $$
DECLARE
    v_role_id BIGINT;
BEGIN
    o_status_code := 0;
    o_status_message := 'role added to user';

    IF p_user_id IS NULL THEN
        o_status_code := 400;
        o_status_message := 'user_id is required';
        RETURN;
    END IF;

    IF p_role_name IS NULL OR BTRIM(p_role_name) = '' THEN
        o_status_code := 400;
        o_status_message := 'role_name is required';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE id = p_user_id
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 404;
        o_status_message := 'user not found';
        RETURN;
    END IF;

    SELECT id
    INTO v_role_id
    FROM roles
    WHERE name = p_role_name;

    IF v_role_id IS NULL THEN
        o_status_code := 404;
        o_status_message := 'role not found';
        RETURN;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM user_roles
        WHERE user_id = p_user_id
          AND role_id = v_role_id
    ) THEN
        o_status_code := 409;
        o_status_message := 'role already assigned to user';
        RETURN;
    END IF;

    INSERT INTO user_roles (user_id, role_id)
    VALUES (p_user_id, v_role_id);

EXCEPTION
    WHEN OTHERS THEN
        o_status_code := 500;
        o_status_message := SQLERRM;
END;
$$;

CREATE OR REPLACE PROCEDURE app_remove_role_from_user(
    IN p_user_id BIGINT,
    IN p_role_name VARCHAR,
    OUT o_status_code INT,
    OUT o_status_message VARCHAR
)
    LANGUAGE plpgsql
    SECURITY DEFINER
AS $$
DECLARE
    v_role_id BIGINT;
BEGIN
    o_status_code := 0;
    o_status_message := 'role removed from user';

    IF p_user_id IS NULL THEN
        o_status_code := 400;
        o_status_message := 'user_id is required';
        RETURN;
    END IF;

    IF p_role_name IS NULL OR BTRIM(p_role_name) = '' THEN
        o_status_code := 400;
        o_status_message := 'role_name is required';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE id = p_user_id
          AND deleted_at IS NULL
    ) THEN
        o_status_code := 404;
        o_status_message := 'user not found';
        RETURN;
    END IF;

    SELECT id
    INTO v_role_id
    FROM roles
    WHERE name = p_role_name;

    IF v_role_id IS NULL THEN
        o_status_code := 404;
        o_status_message := 'role not found';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM user_roles
        WHERE user_id = p_user_id
          AND role_id = v_role_id
    ) THEN
        o_status_code := 404;
        o_status_message := 'role not assigned to user';
        RETURN;
    END IF;

    DELETE FROM user_roles
    WHERE user_id = p_user_id
      AND role_id = v_role_id;

EXCEPTION
    WHEN OTHERS THEN
        o_status_code := 500;
        o_status_message := SQLERRM;
END;
$$;

-- --------------------------------------------
-- 7. Permissions
-- --------------------------------------------

REVOKE ALL ON TABLE users FROM PUBLIC;
REVOKE ALL ON TABLE roles FROM PUBLIC;
REVOKE ALL ON TABLE user_roles FROM PUBLIC;

REVOKE ALL ON TABLE users FROM vexa_app;
REVOKE ALL ON TABLE roles FROM vexa_app;
REVOKE ALL ON TABLE user_roles FROM vexa_app;

REVOKE ALL ON SEQUENCE users_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE roles_id_seq FROM PUBLIC;
REVOKE ALL ON SEQUENCE users_id_seq FROM vexa_app;
REVOKE ALL ON SEQUENCE roles_id_seq FROM vexa_app;

GRANT USAGE ON SCHEMA public TO vexa_app;
GRANT SELECT ON v_users TO vexa_app;

GRANT EXECUTE ON PROCEDURE app_create_user(VARCHAR, VARCHAR, VARCHAR) TO vexa_app;
GRANT EXECUTE ON PROCEDURE app_get_user_by_id(BIGINT) TO vexa_app;
GRANT EXECUTE ON PROCEDURE app_update_user(BIGINT, VARCHAR, VARCHAR, VARCHAR) TO vexa_app;
GRANT EXECUTE ON PROCEDURE app_delete_user(BIGINT) TO vexa_app;
GRANT EXECUTE ON PROCEDURE app_add_role_to_user(BIGINT, VARCHAR) TO vexa_app;
GRANT EXECUTE ON PROCEDURE app_remove_role_from_user(BIGINT, VARCHAR) TO vexa_app;