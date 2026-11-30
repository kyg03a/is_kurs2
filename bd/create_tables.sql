CREATE TABLE roles (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE categories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE booking_statuses (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE problem_statuses (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id INTEGER NOT NULL REFERENCES roles(id),
    name VARCHAR(100) NOT NULL,
    login VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    is_blocked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE items (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    added_by BIGINT NOT NULL REFERENCES users(id),
    name VARCHAR(200) NOT NULL,
    usage_rules TEXT NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    photo_ids TEXT[] NOT NULL DEFAULT '{}',
    CHECK (cardinality(photo_ids) <= 5)
);

CREATE TABLE bookings (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id),
    item_id BIGINT NOT NULL REFERENCES items(id),
    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,
    status_id INTEGER NOT NULL REFERENCES booking_statuses(id),
    taken_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CHECK (ends_at > starts_at)
);

CREATE TABLE returns (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    booking_id BIGINT NOT NULL UNIQUE REFERENCES bookings(id),
    returned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    photo_ids TEXT[] NOT NULL,
    CHECK (cardinality(photo_ids) BETWEEN 1 AND 5)
);

CREATE TABLE problem_reports (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    item_id BIGINT NOT NULL REFERENCES items(id),
    author_id BIGINT NOT NULL REFERENCES users(id),
    reviewed_by BIGINT REFERENCES users(id),
    description TEXT NOT NULL,
    status_id INTEGER NOT NULL REFERENCES problem_statuses(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    closed_at TIMESTAMPTZ
);

CREATE TABLE booking_history (
     id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     booking_id BIGINT NOT NULL REFERENCES bookings(id),
     user_id BIGINT REFERENCES users(id),
     old_status INTEGER REFERENCES booking_statuses(id),
     new_status INTEGER NOT NULL REFERENCES booking_statuses(id),
     created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE problem_history (
     id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
     problem_id BIGINT NOT NULL REFERENCES problem_reports(id),
     actor_id BIGINT NOT NULL REFERENCES users(id),
     old_status INTEGER REFERENCES problem_statuses(id),
     new_status INTEGER NOT NULL REFERENCES problem_statuses(id),
     changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO roles (name) VALUES
    ('GUEST'),
    ('PENDING'),
    ('USER'),
    ('ADMIN');

INSERT INTO booking_statuses (name) VALUES
    ('RESERVED'),
    ('IN_USE'),
    ('COMPLETED'),
    ('CANCELLED'),
    ('EXPIRED');

INSERT INTO problem_statuses (name) VALUES
    ('NEW'),
    ('IN_REVIEW'),
    ('RESOLVED');

CREATE EXTENSION IF NOT EXISTS btree_gist;
