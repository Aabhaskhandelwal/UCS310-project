USE flight_management;

CREATE OR REPLACE VIEW Flight_Details_View AS
SELECT
    f.flight_id,
    f.flight_number,
    f.flight_date,
    f.departure_time,
    f.arrival_time,
    f.status,
    f.available_seats,
    a1.airport_code AS origin_code,
    a1.city AS origin_city,
    a2.airport_code AS destination_code,
    a2.city AS destination_city,
    r.route_type,
    r.distance_km,
    r.duration_minutes,
    at.model_name AS aircraft,
    at.company,
    at.seat_capacity
FROM Flight f
JOIN Route r ON f.route_id = r.route_id
JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
JOIN Airplane_Type at ON f.type_id = at.type_id;

CREATE OR REPLACE VIEW Transaction_Summary_View AS
SELECT
    t.transaction_id,
    t.booking_date,
    t.transaction_type,
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    p.passport_number,
    f.flight_number,
    af.class_type,
    t.seat_number,
    t.booking_status,
    t.payment_status,
    t.charge_amount
FROM Transactions t
JOIN Passengers p ON t.passenger_id = p.passenger_id
JOIN Flight f ON t.flight_id = f.flight_id
JOIN AirFare af ON t.fare_id = af.fare_id;

SELECT * FROM Flight_Details_View
ORDER BY departure_time;

SELECT
    passenger_name,
    passport_number,
    flight_number,
    class_type,
    seat_number,
    booking_status,
    payment_status,
    charge_amount,
    booking_date
FROM Transaction_Summary_View
ORDER BY booking_date DESC;

SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.role,
    e.salary,
    a.airport_name,
    a.city,
    c.country_name
FROM Employees e
JOIN Airport a ON e.airport_id = a.airport_id
JOIN Countries c ON a.country_id = c.country_id
ORDER BY e.role, e.last_name;

SELECT
    flight_number,
    origin_city,
    destination_city,
    departure_time,
    available_seats,
    status
FROM Flight_Details_View
WHERE origin_code = 'DEL'
ORDER BY departure_time;

SELECT
    f.flight_number,
    COUNT(t.transaction_id) AS confirmed_bookings,
    COALESCE(SUM(t.charge_amount), 0) AS total_revenue
FROM Flight f
LEFT JOIN Transactions t
    ON f.flight_id = t.flight_id
   AND t.booking_status = 'Confirmed'
   AND t.payment_status = 'Paid'
GROUP BY f.flight_id, f.flight_number
ORDER BY total_revenue DESC;

SELECT
    fd.origin_city,
    fd.destination_city,
    COUNT(t.transaction_id) AS passenger_count
FROM Flight_Details_View fd
JOIN Transactions t ON fd.flight_id = t.flight_id
WHERE t.booking_status = 'Confirmed'
GROUP BY fd.origin_city, fd.destination_city
ORDER BY passenger_count DESC;

SELECT
    class_type,
    ROUND(AVG(charge_amount), 2) AS avg_base_fare,
    ROUND(AVG(calculate_total_fare(fare_id)), 2) AS avg_total_fare,
    COUNT(*) AS fare_count
FROM AirFare
GROUP BY class_type
ORDER BY avg_total_fare DESC;

SELECT
    role,
    COUNT(*) AS total_employees,
    ROUND(AVG(salary), 2) AS average_salary,
    MIN(salary) AS minimum_salary,
    MAX(salary) AS maximum_salary
FROM Employees
GROUP BY role
ORDER BY total_employees DESC;

SELECT
    f.flight_number,
    COUNT(t.transaction_id) AS booking_count
FROM Flight f
JOIN Transactions t ON f.flight_id = t.flight_id
WHERE t.booking_status = 'Confirmed'
GROUP BY f.flight_id, f.flight_number
HAVING COUNT(t.transaction_id) > 1
ORDER BY booking_count DESC;

SELECT
    fd.origin_city,
    fd.destination_city,
    SUM(t.charge_amount) AS route_revenue,
    COUNT(t.transaction_id) AS total_bookings
FROM Flight_Details_View fd
JOIN Transactions t ON fd.flight_id = t.flight_id
WHERE t.booking_status = 'Confirmed'
GROUP BY fd.origin_city, fd.destination_city
HAVING SUM(t.charge_amount) > 50000
ORDER BY route_revenue DESC;

SELECT
    a.airport_name,
    a.city,
    COUNT(e.employee_id) AS employee_count
FROM Airport a
JOIN Employees e ON a.airport_id = e.airport_id
GROUP BY a.airport_id, a.airport_name, a.city
HAVING COUNT(e.employee_id) > 1
ORDER BY employee_count DESC;

SELECT
    f.flight_number,
    f.departure_time,
    COUNT(t.transaction_id) AS passenger_count
FROM Flight f
JOIN Transactions t ON f.flight_id = t.flight_id
WHERE t.booking_status = 'Confirmed'
GROUP BY f.flight_id, f.flight_number, f.departure_time
HAVING COUNT(t.transaction_id) = (
    SELECT MAX(booking_count)
    FROM (
        SELECT COUNT(*) AS booking_count
        FROM Transactions
        WHERE booking_status = 'Confirmed'
        GROUP BY flight_id
    ) counts
);

SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    SUM(t.charge_amount) AS total_spent
FROM Passengers p
JOIN Transactions t ON p.passenger_id = t.passenger_id
WHERE t.booking_status = 'Confirmed'
GROUP BY p.passenger_id, p.first_name, p.last_name
HAVING total_spent > (
    SELECT AVG(charge_amount)
    FROM Transactions
    WHERE booking_status = 'Confirmed'
)
ORDER BY total_spent DESC;

SELECT
    f.flight_number,
    af.class_type,
    af.charge_amount
FROM AirFare af
JOIN Flight f ON af.flight_id = f.flight_id
WHERE af.charge_amount < (
    SELECT AVG(charge_amount) FROM AirFare
)
ORDER BY af.charge_amount;

SELECT airport_name, city
FROM Airport
WHERE airport_id NOT IN (
    SELECT origin_airport_id FROM Route
);

SELECT
    DATE(booking_date) AS booking_day,
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN booking_status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed,
    SUM(CASE WHEN booking_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
    SUM(CASE WHEN booking_status = 'Pending' THEN 1 ELSE 0 END) AS pending,
    SUM(CASE WHEN payment_status = 'Paid' THEN charge_amount ELSE 0 END) AS revenue
FROM Transactions
GROUP BY DATE(booking_date)
ORDER BY booking_day DESC;

SELECT
    DATE_FORMAT(booking_date, '%Y-%m') AS revenue_month,
    COUNT(*) AS bookings,
    SUM(charge_amount) AS monthly_revenue,
    ROUND(AVG(charge_amount), 2) AS avg_ticket_value
FROM Transactions
WHERE booking_status = 'Confirmed'
GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
ORDER BY revenue_month DESC;

SELECT
    flight_number,
    seat_capacity,
    available_seats,
    seat_capacity - available_seats AS booked_seats,
    ROUND(((seat_capacity - available_seats) / seat_capacity) * 100, 2) AS occupancy_pct
FROM Flight_Details_View
ORDER BY occupancy_pct DESC;

SELECT
    CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
    COUNT(t.transaction_id) AS total_flights,
    SUM(t.charge_amount) AS total_spent
FROM Passengers p
JOIN Transactions t ON p.passenger_id = t.passenger_id
WHERE t.booking_status = 'Confirmed'
GROUP BY p.passenger_id, p.first_name, p.last_name
ORDER BY total_spent DESC
LIMIT 5;

SELECT
    af.class_type,
    COUNT(t.transaction_id) AS tickets_sold,
    SUM(t.charge_amount) AS class_revenue,
    ROUND(
        SUM(t.charge_amount) * 100.0 /
        NULLIF((SELECT SUM(charge_amount) FROM Transactions WHERE booking_status = 'Confirmed'), 0),
        2
    ) AS revenue_share_pct
FROM Transactions t
JOIN AirFare af ON t.fare_id = af.fare_id
WHERE t.booking_status = 'Confirmed'
GROUP BY af.class_type
ORDER BY class_revenue DESC;
