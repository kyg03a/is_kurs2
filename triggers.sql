CREATE OR REPLACE FUNCTION check_booking_creation()
    RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM users u
                 JOIN roles r ON u.role_id = r.id
        WHERE u.id = NEW.user_id
          AND r.name IN ('USER', 'ADMIN')
          AND NOT u.is_blocked
    ) THEN
        RAISE EXCEPTION 'Пользователь не может бронировать';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM items
        WHERE id = NEW.item_id AND is_available
    ) THEN
        RAISE EXCEPTION 'Предмет недоступен';
    END IF;

    IF NEW.starts_at < NOW() THEN
        RAISE EXCEPTION 'Начало брони в прошлом';
    END IF;

    IF NEW.status_id IS DISTINCT FROM (
        SELECT id FROM booking_statuses
        WHERE name = 'RESERVED'
    ) OR NEW.taken_at IS NOT NULL THEN
        RAISE EXCEPTION 'Некорректное состояние новой брони';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM bookings b
                 JOIN booking_statuses s ON b.status_id = s.id
        WHERE b.item_id = NEW.item_id
          AND s.name = 'IN_USE'
          AND b.ends_at <= NOW()
    ) THEN
        RAISE EXCEPTION 'Предмет не возвращён вовремя';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_booking_creation
    BEFORE INSERT ON bookings
    FOR EACH ROW
EXECUTE FUNCTION check_booking_creation();





ALTER TABLE bookings
ADD CONSTRAINT no_overlapping_bookings
EXCLUDE USING gist (
    item_id WITH =,
    tstzrange(starts_at, ends_at, '[)') WITH &&)
    WHERE (status_id IN (1, 2)
);





CREATE OR REPLACE FUNCTION check_booking_status()
    RETURNS TRIGGER AS $$
BEGIN
    IF NOT (
        (OLD.status_id = 1 AND NEW.status_id IN (2, 4, 5))
            OR
        (OLD.status_id = 2 AND NEW.status_id = 3)
        ) THEN
        RAISE EXCEPTION 'Недопустимое изменение статуса брони';
    END IF;

    IF NEW.status_id = 3 AND NOT EXISTS (
        SELECT 1 FROM returns
        WHERE booking_id = NEW.id
    ) THEN
        RAISE EXCEPTION 'Предмет не возвращён';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_booking_status
    BEFORE UPDATE OF status_id ON bookings
    FOR EACH ROW
    WHEN (OLD.status_id IS DISTINCT FROM NEW.status_id)
EXECUTE FUNCTION check_booking_status();






CREATE OR REPLACE FUNCTION check_booking_take()
    RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM users
        WHERE id = NEW.user_id AND is_blocked
    ) THEN
        RAISE EXCEPTION 'Пользователь заблокирован';
    END IF;

    IF NOW() < NEW.starts_at OR NOW() >= NEW.ends_at THEN
        RAISE EXCEPTION 'Сейчас нельзя получить предмет';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM items
        WHERE id = NEW.item_id AND is_available
    ) THEN
        RAISE EXCEPTION 'Предмет недоступен';
    END IF;

    IF EXISTS (
        SELECT 1 FROM bookings
        WHERE item_id = NEW.item_id
          AND status_id = 2
          AND id <> NEW.id
    ) THEN
        RAISE EXCEPTION 'Предмет ещё используется';
    END IF;

    NEW.taken_at := NOW();

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_check_booking_take
    BEFORE UPDATE OF status_id ON bookings
    FOR EACH ROW
    WHEN (OLD.status_id = 1 AND NEW.status_id = 2)
EXECUTE FUNCTION check_booking_take();




CREATE OR REPLACE FUNCTION check_return()
    RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM bookings
        WHERE id = NEW.booking_id
          AND status_id = 2
          AND taken_at <= NEW.returned_at
    ) THEN
        RAISE EXCEPTION 'Возврат невозможен';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_return
    BEFORE INSERT ON returns
    FOR EACH ROW
EXECUTE FUNCTION check_return();




CREATE OR REPLACE FUNCTION complete_booking()
    RETURNS TRIGGER AS $$
BEGIN
    UPDATE bookings
    SET status_id = 3
    WHERE id = NEW.booking_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_complete_booking
    AFTER INSERT ON returns
    FOR EACH ROW
EXECUTE FUNCTION complete_booking();




CREATE OR REPLACE FUNCTION cancel_blocked_bookings()
    RETURNS TRIGGER AS $$
BEGIN
    UPDATE bookings
    SET status_id = 4
    WHERE user_id = NEW.id
      AND status_id = 1;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cancel_blocked_bookings
    AFTER UPDATE OF is_blocked ON users
    FOR EACH ROW
    WHEN (OLD.is_blocked = FALSE AND NEW.is_blocked = TRUE)
EXECUTE FUNCTION cancel_blocked_bookings();




CREATE OR REPLACE FUNCTION cancel_unavailable_bookings()
    RETURNS TRIGGER AS $$
BEGIN
    UPDATE bookings
    SET status_id = 4
    WHERE item_id = NEW.id AND status_id = 1;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_cancel_unavailable_bookings
    AFTER UPDATE OF is_available ON items
    FOR EACH ROW
    WHEN (OLD.is_available = TRUE AND NEW.is_available = FALSE)
EXECUTE FUNCTION cancel_unavailable_bookings();





CREATE OR REPLACE FUNCTION disable_problem_item()
    RETURNS TRIGGER AS $$
BEGIN
    UPDATE items
    SET is_available = FALSE
    WHERE id = NEW.item_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_disable_problem_item
    AFTER INSERT ON problem_reports
    FOR EACH ROW
EXECUTE FUNCTION disable_problem_item();




CREATE OR REPLACE FUNCTION save_booking_history()
    RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT'
        OR OLD.status_id IS DISTINCT FROM NEW.status_id THEN

        INSERT INTO booking_history (
            booking_id, user_id, old_status, new_status
        )
        VALUES (
                   NEW.id,
                   NULLIF(current_setting('app.user_id', TRUE), '')::BIGINT,
                   OLD.status_id,
                   NEW.status_id
               );

    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_booking_history
    AFTER INSERT OR UPDATE OF status_id ON bookings
    FOR EACH ROW
EXECUTE FUNCTION save_booking_history();




CREATE OR REPLACE FUNCTION save_problem_history()
    RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT'
        OR OLD.status_id IS DISTINCT FROM NEW.status_id THEN

        INSERT INTO problem_history (
            problem_id, actor_id, old_status, new_status
        )
        VALUES (
                   NEW.id,
                   COALESCE(
                           NULLIF(current_setting('app.user_id', TRUE), '')::BIGINT,
                           NEW.reviewed_by,
                           NEW.author_id
                   ),
                   OLD.status_id,
                   NEW.status_id
               );

    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_problem_history
    AFTER INSERT OR UPDATE OF status_id ON problem_reports
    FOR EACH ROW
EXECUTE FUNCTION save_problem_history();






