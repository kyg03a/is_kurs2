INSERT INTO categories (name)
VALUES ('Техника');

INSERT INTO users (role_id, name, login, password_hash)
VALUES
    (3, 'Иван', 'ivan', 'test'),
    (2, 'Пётр', 'petr', 'test');

INSERT INTO items (
    category_id, added_by, name,
    usage_rules, is_available
)
VALUES (1, 1, 'Утюг', 'Не ронять', TRUE);

INSERT INTO bookings (
    user_id, item_id, starts_at, ends_at, status_id
)
VALUES (
           1, 1,
           NOW() + INTERVAL '1 hour',
           NOW() + INTERVAL '2 hours',
           1
       );

INSERT INTO bookings (
    user_id, item_id, starts_at, ends_at, status_id
)
VALUES (
           1, 1,
           CURRENT_DATE + INTERVAL '1 day 10 hours',
           CURRENT_DATE + INTERVAL '1 day 12 hours',
           1
       );

INSERT INTO bookings (
    user_id, item_id, starts_at, ends_at, status_id
)
VALUES (
           1, 1,
           CURRENT_DATE + INTERVAL '1 day 11 hours',
           CURRENT_DATE + INTERVAL '1 day 13 hours',
           1
       );




