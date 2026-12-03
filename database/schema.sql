-- ============================================================
-- SAMS Database Schema (PostgreSQL 16)
-- Student: Saurav Pun (ID: 233026)
-- Unit: BISY3008 - A1 Portfolio Task 2
-- ============================================================

-- ------------------------------------------------------------
-- 1. CREATE DATABASE


CREATE DATABASE sams;
USE DATABASE sams; 

-- ------------------------------------------------------------
--  CREATE TABLES
-- ------------------------------------------------------------

CREATE TABLE role (
    role_id     SERIAL PRIMARY KEY,
    role_name   VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE "user" (
    user_id         SERIAL PRIMARY KEY,
    username        VARCHAR(50) NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    role_id         INT NOT NULL REFERENCES role(role_id) ON DELETE RESTRICT,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_user_email ON "user"(email);

CREATE TABLE unit (
    unit_id         SERIAL PRIMARY KEY,
    unit_code       VARCHAR(10) NOT NULL UNIQUE,
    unit_name       VARCHAR(100) NOT NULL,
    credit_points   INT NOT NULL CHECK (credit_points > 0)
);

CREATE TABLE class (
    class_id        SERIAL PRIMARY KEY,
    unit_id         INT NOT NULL REFERENCES unit(unit_id) ON DELETE RESTRICT,
    class_name      VARCHAR(50) NOT NULL,
    lecturer_id     INT NOT NULL REFERENCES "user"(user_id) ON DELETE RESTRICT,
    semester        VARCHAR(20) NOT NULL,
    year            INT NOT NULL
);

CREATE TABLE session (
    session_id      SERIAL PRIMARY KEY,
    class_id        INT NOT NULL REFERENCES class(class_id) ON DELETE CASCADE,
    session_date    DATE NOT NULL,
    start_time      TIME NOT NULL,
    end_time        TIME NOT NULL,
    topic           VARCHAR(200),
    status          VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                    CHECK (status IN ('Scheduled','Completed','Cancelled'))
);

CREATE TABLE enrolment (
    enrolment_id    SERIAL PRIMARY KEY,
    student_id      INT NOT NULL REFERENCES "user"(user_id) ON DELETE RESTRICT,
    class_id        INT NOT NULL REFERENCES class(class_id) ON DELETE CASCADE,
    enrolled_date   DATE NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'Active'
                    CHECK (status IN ('Active','Withdrawn')),
    UNIQUE (student_id, class_id)
);

CREATE TABLE attendance (
    attendance_id   SERIAL PRIMARY KEY,
    session_id      INT NOT NULL REFERENCES session(session_id) ON DELETE CASCADE,
    student_id      INT NOT NULL REFERENCES "user"(user_id) ON DELETE RESTRICT,
    status          VARCHAR(10) NOT NULL
                    CHECK (status IN ('Present','Late','Absent')),
    method          VARCHAR(10) NOT NULL CHECK (method IN ('QR','Manual')),
    recorded_at     TIMESTAMP NOT NULL DEFAULT NOW(),
    recorded_by     INT REFERENCES "user"(user_id),
    UNIQUE (session_id, student_id)
);
CREATE INDEX idx_attendance_session_student ON attendance(session_id, student_id);

CREATE TABLE qr_token (
    token_id        SERIAL PRIMARY KEY,
    session_id      INT NOT NULL REFERENCES session(session_id) ON DELETE CASCADE,
    generated_by    INT NOT NULL REFERENCES "user"(user_id),
    token_value     VARCHAR(255) NOT NULL UNIQUE,
    expires_at      TIMESTAMP NOT NULL,
    is_active       BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_qr_token_value ON qr_token(token_value);

CREATE TABLE alert (
    alert_id                SERIAL PRIMARY KEY,
    student_id              INT NOT NULL REFERENCES "user"(user_id) ON DELETE CASCADE,
    unit_id                 INT NOT NULL REFERENCES unit(unit_id) ON DELETE CASCADE,
    attendance_percentage   DECIMAL(5,2) NOT NULL
                            CHECK (attendance_percentage BETWEEN 0 AND 100),
    triggered_at            TIMESTAMP NOT NULL DEFAULT NOW(),
    is_acknowledged         BOOLEAN NOT NULL DEFAULT FALSE
);

-- ------------------------------------------------------------
-- SEED DATA
-- ------------------------------------------------------------
INSERT INTO role (role_name) VALUES ('Admin'), ('Lecturer'), ('Student');