USE flight_management;

DELIMITER //

DROP PROCEDURE IF EXISTS generate_flight_manifest //
CREATE PROCEDURE generate_flight_manifest(IN p_flight_id INT)
BEGIN

    DECLARE v_done          INT          DEFAULT FALSE;
    DECLARE v_passenger     VARCHAR(101);
    DECLARE v_seat          VARCHAR(6);
    DECLARE v_class         VARCHAR(20);
    DECLARE v_fare          DECIMAL(10,2);
    DECLARE v_row_count     INT          DEFAULT 0;


    DECLARE manifest_cursor CURSOR FOR
        SELECT
            CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
            t.seat_number,
            af.class_type,
            t.charge_amount
        FROM Transactions t
        JOIN Passengers p ON t.passenger_id = p.passenger_id
        JOIN AirFare    af ON t.fare_id      = af.fare_id
        WHERE t.flight_id      = p_flight_id
          AND t.booking_status = 'Confirmed'
        ORDER BY t.seat_number;


    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;


    OPEN manifest_cursor;

    manifest_loop: LOOP
        FETCH manifest_cursor
        INTO v_passenger, v_seat, v_class, v_fare;


        IF v_done THEN
            LEAVE manifest_loop;
        END IF;

        SET v_row_count = v_row_count + 1;


        SELECT
            v_row_count    AS row_num,
            v_passenger    AS passenger_name,
            v_seat         AS seat,
            v_class        AS class,
            v_fare         AS amount_paid_inr;

    END LOOP manifest_loop;

    CLOSE manifest_cursor;


    SELECT CONCAT('Manifest complete. Total confirmed passengers: ', v_row_count) AS summary;

END //

DROP PROCEDURE IF EXISTS generate_revenue_report //
CREATE PROCEDURE generate_revenue_report()
BEGIN

    DECLARE v_done          INT          DEFAULT FALSE;
    DECLARE v_flight_id     INT;
    DECLARE v_flight_number VARCHAR(15);
    DECLARE v_origin        VARCHAR(100);
    DECLARE v_destination   VARCHAR(100);
    DECLARE v_flight_date   DATE;
    DECLARE v_revenue       DECIMAL(12,2);
    DECLARE v_running_total DECIMAL(12,2) DEFAULT 0;
    DECLARE v_row_count     INT           DEFAULT 0;


    DECLARE flight_cursor CURSOR FOR
        SELECT
            f.flight_id,
            f.flight_number,
            a1.city AS origin,
            a2.city AS destination,
            f.flight_date
        FROM Flight f
        JOIN Route   r  ON f.route_id = r.route_id
        JOIN Airport a1 ON r.origin_airport_id      = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        WHERE f.status = 'Scheduled'
        ORDER BY f.flight_date, f.flight_number;


    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    OPEN flight_cursor;

    revenue_loop: LOOP
        FETCH flight_cursor
        INTO v_flight_id, v_flight_number, v_origin, v_destination, v_flight_date;

        IF v_done THEN
            LEAVE revenue_loop;
        END IF;

        SET v_row_count = v_row_count + 1;


        SET v_revenue       = flight_revenue(v_flight_id);
        SET v_running_total = v_running_total + v_revenue;

        SELECT
            v_row_count                                           AS row_num,
            v_flight_number                                       AS flight,
            CONCAT(v_origin, ' -> ', v_destination)              AS route,
            v_flight_date                                         AS date,
            v_revenue                                             AS flight_revenue_inr,
            v_running_total                                       AS running_total_inr;

    END LOOP revenue_loop;

    CLOSE flight_cursor;


    SELECT
        v_row_count     AS flights_processed,
        v_running_total AS total_revenue_inr,
        'Report complete' AS status;

END //

DELIMITER ;
