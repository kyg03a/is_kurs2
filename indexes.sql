CREATE UNIQUE INDEX unique_item_in_use
    ON bookings (item_id)
    WHERE status_id = 2;


CREATE INDEX idx_bookings_user_status
    ON bookings (user_id, status_id);

CREATE INDEX idx_bookings_item -- поиск истории броней предм
    ON bookings (item_id);

CREATE INDEX idx_bookings_status_end -- поиск броней с истек срок
    ON bookings (status_id, ends_at);

CREATE INDEX idx_problem_reports_status -- поиск соо ожид рассмотр
    ON problem_reports (status_id);

CREATE INDEX idx_booking_history
    ON booking_history (booking_id);

CREATE INDEX idx_problem_history
    ON problem_history (problem_id);

CREATE INDEX idx_items_category
    ON items (category_id);