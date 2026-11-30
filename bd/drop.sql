DROP TABLE IF EXISTS problem_history;
DROP TABLE IF EXISTS booking_history;
DROP TABLE IF EXISTS problem_reports;
DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS problem_statuses;
DROP TABLE IF EXISTS booking_statuses;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS roles;

DROP FUNCTION IF EXISTS check_booking_creation();
DROP FUNCTION IF EXISTS check_booking_status();
DROP FUNCTION IF EXISTS check_booking_take();
DROP FUNCTION IF EXISTS check_return();
DROP FUNCTION IF EXISTS complete_booking();
DROP FUNCTION IF EXISTS cancel_blocked_bookings();
DROP FUNCTION IF EXISTS cancel_unavailable_bookings();
DROP FUNCTION IF EXISTS disable_problem_item();
DROP FUNCTION IF EXISTS check_problem_status();
DROP FUNCTION IF EXISTS save_booking_history();
DROP FUNCTION IF EXISTS save_problem_history();

DROP FUNCTION IF EXISTS create_booking(
    BIGINT, BIGINT, TIMESTAMPTZ, TIMESTAMPTZ
);

DROP PROCEDURE IF EXISTS cancel_booking(BIGINT);
DROP PROCEDURE IF EXISTS take_item(BIGINT);
DROP PROCEDURE IF EXISTS return_item(BIGINT, TEXT[]);
DROP PROCEDURE IF EXISTS expire_bookings();