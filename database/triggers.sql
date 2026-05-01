USE flight_management;

DELIMITER //

DROP TRIGGER IF EXISTS trg_before_transaction_insert //
CREATE TRIGGER trg_before_transaction_insert
BEFORE INSERT ON Transactions
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_available_seats INT;
    DECLARE v_fare_flight_id INT;
    DECLARE v_departure_date DATE;
    DECLARE v_duplicate_seat INT DEFAULT 0;

    SELECT status, available_seats, flight_date
    INTO v_status, v_available_seats, v_departure_date
    FROM Flight
    WHERE flight_id = NEW.flight_id;

    SELECT flight_id
    INTO v_fare_flight_id
    FROM AirFare
    WHERE fare_id = NEW.fare_id;

    IF v_status <> 'Scheduled' AND NEW.booking_status IN ('Confirmed', 'Pending') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot book: flight is not scheduled';
    END IF;

    IF v_available_seats <= 0 AND NEW.booking_status = 'Confirmed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot book: no seats available';
    END IF;

    IF v_fare_flight_id <> NEW.flight_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot book: selected fare does not belong to flight';
    END IF;

    SELECT COUNT(*)
    INTO v_duplicate_seat
    FROM Transactions
    WHERE flight_id = NEW.flight_id
      AND seat_number = NEW.seat_number
      AND booking_status IN ('Confirmed', 'Pending');

    IF v_duplicate_seat > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot book: seat already assigned on this flight';
    END IF;

    IF NEW.departure_date IS NULL THEN
        SET NEW.departure_date = v_departure_date;
    END IF;

    IF NEW.charge_amount IS NULL OR NEW.charge_amount = 0 THEN
        SET NEW.charge_amount = calculate_total_fare(NEW.fare_id);
    END IF;
END //

DROP TRIGGER IF EXISTS trg_after_transaction_insert //
CREATE TRIGGER trg_after_transaction_insert
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    IF NEW.booking_status = 'Confirmed' THEN
        UPDATE Flight
        SET available_seats = available_seats - 1
        WHERE flight_id = NEW.flight_id;
    END IF;

    INSERT INTO Booking_Log (
        transaction_id,
        old_status,
        new_status,
        change_description
    ) VALUES (
        NEW.transaction_id,
        NULL,
        NEW.booking_status,
        CONCAT('Booking created with status ', NEW.booking_status)
    );
END //

DROP TRIGGER IF EXISTS trg_before_transaction_update //
CREATE TRIGGER trg_before_transaction_update
BEFORE UPDATE ON Transactions
FOR EACH ROW
BEGIN
    DECLARE v_available_seats INT DEFAULT 0;
    DECLARE v_duplicate_seat INT DEFAULT 0;

    IF OLD.booking_status <> 'Confirmed' AND NEW.booking_status = 'Confirmed' THEN
        SELECT available_seats
        INTO v_available_seats
        FROM Flight
        WHERE flight_id = NEW.flight_id;

        IF v_available_seats <= 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot confirm: no seats available';
        END IF;
    END IF;

    IF NEW.seat_number <> OLD.seat_number OR NEW.flight_id <> OLD.flight_id THEN
        SELECT COUNT(*)
        INTO v_duplicate_seat
        FROM Transactions
        WHERE transaction_id <> NEW.transaction_id
          AND flight_id = NEW.flight_id
          AND seat_number = NEW.seat_number
          AND booking_status IN ('Confirmed', 'Pending');

        IF v_duplicate_seat > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot update: seat already assigned on this flight';
        END IF;
    END IF;
END //

DROP TRIGGER IF EXISTS trg_after_transaction_update //
CREATE TRIGGER trg_after_transaction_update
AFTER UPDATE ON Transactions
FOR EACH ROW
BEGIN
    IF OLD.booking_status <> NEW.booking_status THEN
        INSERT INTO Booking_Log (
            transaction_id,
            old_status,
            new_status,
            change_description
        ) VALUES (
            NEW.transaction_id,
            OLD.booking_status,
            NEW.booking_status,
            CONCAT('Booking status changed from ', OLD.booking_status, ' to ', NEW.booking_status)
        );
    END IF;

    IF OLD.booking_status = 'Confirmed' AND NEW.booking_status = 'Cancelled' THEN
        UPDATE Flight
        SET available_seats = available_seats + 1
        WHERE flight_id = NEW.flight_id;
    ELSEIF OLD.booking_status <> 'Confirmed' AND NEW.booking_status = 'Confirmed' THEN
        UPDATE Flight
        SET available_seats = available_seats - 1
        WHERE flight_id = NEW.flight_id;
    END IF;
END //

DELIMITER ;
