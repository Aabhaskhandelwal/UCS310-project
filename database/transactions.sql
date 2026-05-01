USE flight_management;

START TRANSACTION;

CALL book_ticket(1, 1, 1, '18C', @transaction_id, @booking_result);

SELECT @transaction_id AS transaction_id, @booking_result AS result;

COMMIT;

START TRANSACTION;

INSERT INTO Passengers (
    first_name, last_name, address, gender, email, phone,
    passport_number, date_of_birth, nationality_country_id
) VALUES (
    'Test', 'Rollback', 'Temporary Address', 'Other',
    'rollback@example.com', '9000000000', 'RBK123456',
    '1996-01-01', 1
);

SAVEPOINT passenger_created;

INSERT INTO Transactions (
    passenger_id, flight_id, fare_id, seat_number,
    booking_status, payment_status, charge_amount
) VALUES (
    LAST_INSERT_ID(), 1, 1, '18D',
    'Confirmed', 'Paid', calculate_total_fare(1)
);

ROLLBACK;

START TRANSACTION;

INSERT INTO Passengers (
    first_name, last_name, address, gender, email, phone,
    passport_number, date_of_birth, nationality_country_id
) VALUES (
    'Asha', 'Savepoint', 'Sector 22, Chandigarh', 'Female',
    'asha.savepoint@example.com', '9000000001', 'SVP123456',
    '1994-02-10', 1
);

SET @new_passenger_id = LAST_INSERT_ID();

INSERT INTO Transactions (
    passenger_id, flight_id, fare_id, seat_number,
    booking_status, payment_status, payment_method, charge_amount
) VALUES (
    @new_passenger_id, 2, 3, '16A',
    'Confirmed', 'Paid', 'UPI', calculate_total_fare(3)
);

SAVEPOINT first_booking_done;

INSERT INTO Transactions (
    passenger_id, flight_id, fare_id, seat_number,
    booking_status, payment_status, payment_method, charge_amount
) VALUES (
    @new_passenger_id, 3, 5, '21C',
    'Pending', 'Unpaid', 'Card', calculate_total_fare(5)
);

ROLLBACK TO SAVEPOINT first_booking_done;

COMMIT;

START TRANSACTION;

CALL update_booking_status(1, 'Cancelled', @cancel_result);

SELECT @cancel_result AS cancellation_result;

COMMIT;

START TRANSACTION;

SAVEPOINT before_fare_update;

UPDATE AirFare
SET charge_amount = ROUND(charge_amount * 1.10, 2)
WHERE class_type = 'Economy';

SAVEPOINT after_economy_update;

UPDATE AirFare
SET charge_amount = ROUND(charge_amount * 1.05, 2)
WHERE class_type = 'Business';

ROLLBACK TO SAVEPOINT after_economy_update;

COMMIT;
