USE flight_management;

DELIMITER //

DROP FUNCTION IF EXISTS calculate_total_fare //
CREATE FUNCTION calculate_total_fare(p_fare_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_charge DECIMAL(10,2);
    DECLARE v_tax DECIMAL(5,2);

    SELECT charge_amount, tax_percentage
    INTO v_charge, v_tax
    FROM AirFare
    WHERE fare_id = p_fare_id;

    RETURN ROUND(v_charge + (v_charge * v_tax / 100), 2);
END //

DROP FUNCTION IF EXISTS flight_revenue //
CREATE FUNCTION flight_revenue(p_flight_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_revenue DECIMAL(12,2);

    SELECT COALESCE(SUM(charge_amount), 0)
    INTO v_revenue
    FROM Transactions
    WHERE flight_id = p_flight_id
      AND booking_status = 'Confirmed'
      AND payment_status = 'Paid';

    RETURN v_revenue;
END //

DROP FUNCTION IF EXISTS has_seat_available //
CREATE FUNCTION has_seat_available(p_flight_id INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    DECLARE v_available INT;

    SELECT available_seats
    INTO v_available
    FROM Flight
    WHERE flight_id = p_flight_id;

    RETURN v_available > 0;
END //

DROP PROCEDURE IF EXISTS book_ticket //
CREATE PROCEDURE book_ticket(
    IN p_passenger_id INT,
    IN p_flight_id INT,
    IN p_fare_id INT,
    IN p_seat_number VARCHAR(6),
    OUT p_transaction_id INT,
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_available_seats INT DEFAULT 0;
    DECLARE v_status VARCHAR(20);
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_duplicate_seat INT DEFAULT 0;
    DECLARE v_fare_flight_id INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_transaction_id = -1;
        SET p_result = 'FAILED: Booking transaction rolled back';
    END;

    START TRANSACTION;

    SELECT available_seats, status
    INTO v_available_seats, v_status
    FROM Flight
    WHERE flight_id = p_flight_id
    FOR UPDATE;

    SELECT flight_id
    INTO v_fare_flight_id
    FROM AirFare
    WHERE fare_id = p_fare_id;

    SELECT COUNT(*)
    INTO v_duplicate_seat
    FROM Transactions
    WHERE flight_id = p_flight_id
      AND seat_number = p_seat_number
      AND booking_status IN ('Confirmed', 'Pending');

    IF v_status <> 'Scheduled' THEN
        ROLLBACK;
        SET p_transaction_id = -1;
        SET p_result = 'FAILED: Flight is not scheduled';
    ELSEIF v_available_seats <= 0 THEN
        ROLLBACK;
        SET p_transaction_id = -1;
        SET p_result = 'FAILED: No seats available';
    ELSEIF v_fare_flight_id <> p_flight_id THEN
        ROLLBACK;
        SET p_transaction_id = -1;
        SET p_result = 'FAILED: Fare does not belong to selected flight';
    ELSEIF v_duplicate_seat > 0 THEN
        ROLLBACK;
        SET p_transaction_id = -1;
        SET p_result = 'FAILED: Seat already assigned on this flight';
    ELSE
        SET v_total = calculate_total_fare(p_fare_id);

        INSERT INTO Transactions (
            transaction_type,
            passenger_id,
            flight_id,
            fare_id,
            seat_number,
            booking_status,
            payment_status,
            payment_method,
            charge_amount
        ) VALUES (
            'Booking',
            p_passenger_id,
            p_flight_id,
            p_fare_id,
            p_seat_number,
            'Confirmed',
            'Paid',
            'Card',
            v_total
        );

        SET p_transaction_id = LAST_INSERT_ID();
        SET p_result = CONCAT('SUCCESS: Ticket booked. Total amount INR ', v_total);
        COMMIT;
    END IF;
END //

DROP PROCEDURE IF EXISTS record_transaction //
CREATE PROCEDURE record_transaction(
    IN p_passenger_id INT,
    IN p_flight_id INT,
    IN p_fare_id INT,
    IN p_seat_number VARCHAR(6),
    IN p_payment_status VARCHAR(20),
    OUT p_transaction_id INT
)
BEGIN
    INSERT INTO Transactions (
        transaction_type,
        passenger_id,
        flight_id,
        fare_id,
        seat_number,
        booking_status,
        payment_status,
        charge_amount
    ) VALUES (
        'Booking',
        p_passenger_id,
        p_flight_id,
        p_fare_id,
        p_seat_number,
        'Pending',
        p_payment_status,
        calculate_total_fare(p_fare_id)
    );

    SET p_transaction_id = LAST_INSERT_ID();
END //

DROP PROCEDURE IF EXISTS update_booking_status //
CREATE PROCEDURE update_booking_status(
    IN p_transaction_id INT,
    IN p_new_status VARCHAR(20),
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_current_status VARCHAR(20);

    SELECT COUNT(*)
    INTO v_exists
    FROM Transactions
    WHERE transaction_id = p_transaction_id;

    IF v_exists = 0 THEN
        SET p_result = 'FAILED: Transaction not found';
    ELSE
        SELECT booking_status
        INTO v_current_status
        FROM Transactions
        WHERE transaction_id = p_transaction_id
        FOR UPDATE;

        IF v_current_status = 'Cancelled' THEN
            SET p_result = 'FAILED: Booking already cancelled';
        ELSE
            UPDATE Transactions
            SET booking_status = p_new_status,
                transaction_type = CASE
                    WHEN p_new_status = 'Cancelled' THEN 'Cancellation'
                    ELSE transaction_type
                END,
                payment_status = CASE
                    WHEN p_new_status = 'Cancelled' THEN 'Refunded'
                    WHEN p_new_status = 'Confirmed' THEN 'Paid'
                    ELSE payment_status
                END
            WHERE transaction_id = p_transaction_id;

            SET p_result = CONCAT('SUCCESS: Booking status updated to ', p_new_status);
        END IF;
    END IF;
END //

DROP PROCEDURE IF EXISTS get_flight_passengers //
CREATE PROCEDURE get_flight_passengers(IN p_flight_id INT)
BEGIN
    SELECT
        p.passenger_id,
        CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
        p.passport_number,
        t.seat_number,
        t.booking_status,
        t.payment_status,
        t.charge_amount
    FROM Transactions t
    JOIN Passengers p ON t.passenger_id = p.passenger_id
    WHERE t.flight_id = p_flight_id
      AND t.booking_status <> 'Cancelled'
    ORDER BY t.seat_number;
END //

DROP PROCEDURE IF EXISTS cancel_flight //
CREATE PROCEDURE cancel_flight(
    IN p_flight_id INT,
    OUT p_cancelled_count INT
)
BEGIN
    START TRANSACTION;

    UPDATE Transactions
    SET booking_status = 'Cancelled',
        payment_status = 'Refunded',
        transaction_type = 'Cancellation'
    WHERE flight_id = p_flight_id
      AND booking_status <> 'Cancelled';

    SET p_cancelled_count = ROW_COUNT();

    UPDATE Flight
    SET status = 'Cancelled'
    WHERE flight_id = p_flight_id;

    COMMIT;
END //

DELIMITER ;
