CREATE OR REPLACE FUNCTION create_booking(
    p_user_id BIGINT,
    p_item_id BIGINT,
    p_starts_at TIMESTAMPTZ,
    p_ends_at TIMESTAMPTZ
)
    RETURNS BIGINT AS $$
DECLARE
    v_id BIGINT;
BEGIN
    INSERT INTO bookings (
        user_id, item_id, starts_at, ends_at, status_id
    )
    VALUES (
               p_user_id, p_item_id, p_starts_at, p_ends_at, 1
           )
    RETURNING id INTO v_id;

    RETURN v_id;
END;
$$ LANGUAGE plpgsql;



CREATE OR REPLACE PROCEDURE cancel_booking(p_id BIGINT)
AS $$
BEGIN
    UPDATE bookings
    SET status_id = 4
    WHERE id = p_id;
END;
$$ LANGUAGE plpgsql;




CREATE OR REPLACE PROCEDURE take_item(p_id BIGINT)
AS $$
BEGIN
    UPDATE bookings
    SET status_id = 2
    WHERE id = p_id;
END;
$$ LANGUAGE plpgsql;




CREATE OR REPLACE PROCEDURE return_item(
    p_id BIGINT,
    p_photo_ids TEXT[]
)
AS $$
BEGIN
    INSERT INTO returns (booking_id, photo_ids)
    VALUES (p_id, p_photo_ids);
END;
$$ LANGUAGE plpgsql;




CREATE OR REPLACE PROCEDURE expire_bookings()
AS $$
BEGIN
    UPDATE bookings
    SET status_id = 5
    WHERE status_id = 1
      AND ends_at <= NOW();
END;
$$ LANGUAGE plpgsql;