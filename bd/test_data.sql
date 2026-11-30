
INSERT INTO categories (name)
VALUES
    ('Бытовая техника'),
    ('Инструменты'),
    ('Настольные игры'),
    ('Книги'),
    ('Посуда'),
    ('Зонты'),
    ('Химия');


INSERT INTO users (role_id, name, login, password_hash)
VALUES
    (3, 'Дмитрий', 'dima69', 'test_hash'),
    (3, 'Анна', 'anna69', 'test_hash'),
    (3, 'Максим', 'max69', 'test_hash'),
    (3, 'Екатерина', 'katya69', 'test_hash'),
    (2, 'Андрей', 'andrey69', 'test_hash'),
    (2, 'Сергей', 'sergey69', 'test_hash'),
    (4, 'Алексей', 'admin', 'test_hash'),
    (4, 'Александра', 'admin2', 'test_hash')
RETURNING id, name, role_id;

INSERT INTO items (
    category_id, added_by, name,
    usage_rules, is_available
)
VALUES
    (1, 3, 'Утюг', 'Не ронять', TRUE),
    (1, 4, 'Фен', 'Беречь от воды', TRUE),
    (2, 5, 'Молоток', 'Использовать по назначению', TRUE),
    (3, 6, 'Покер', 'Не терять фишки', TRUE),
    (4, 7, '1984', 'Не портить страницы', TRUE),
    (1, 3, 'PlayStation', 'Не ронять', TRUE),
    (5, 4, 'Чёрный зонтик', 'Просушить после использования', TRUE),
    (1, 5, 'Чайник', 'Не включать без воды', TRUE),
    (1, 6, 'Вентилятор', 'Не оставлять включённым', TRUE);


INSERT INTO bookings (
    user_id, item_id, starts_at, ends_at, status_id
)
VALUES
    (3, 11, NOW() + INTERVAL '1 hour',NOW() + INTERVAL '2 hours', 1),
    (4, 12, NOW() + INTERVAL '2 hours',NOW() + INTERVAL '3 hours', 1),
    (1, 13, NOW() + INTERVAL '3 hours',NOW() + INTERVAL '4 hours', 1),
    (2, 14, NOW() + INTERVAL '4 hours',NOW() + INTERVAL '5 hours', 1),
    (3, 17, NOW() + INTERVAL '5 hours',NOW() + INTERVAL '6 hours', 1);

INSERT INTO problem_reports (
    item_id, author_id, description, status_id
)
VALUES
    (24, 3, 'Чайник не включается', 1);


CALL cancel_booking(4);