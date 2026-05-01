"""
Read/query helpers for the Flight Management System.
The database stays SQL-first; this module only exposes result sets for UI pages.
"""

from app.db import execute_query


def get_dashboard_metrics():
    query = """
        SELECT
            (SELECT COUNT(*) FROM Flight) AS flights,
            (SELECT COUNT(*) FROM Passengers) AS passengers,
            (SELECT COUNT(*) FROM Transactions) AS bookings,
            (SELECT COUNT(*) FROM Transactions WHERE booking_status = 'Confirmed') AS confirmed_bookings,
            (SELECT COUNT(*) FROM Employees) AS employees,
            (SELECT COALESCE(SUM(charge_amount), 0)
               FROM Transactions
              WHERE booking_status = 'Confirmed'
                AND payment_status = 'Paid') AS revenue,
            (SELECT ROUND(AVG(occupancy_pct), 2)
               FROM (
                    SELECT ((at.seat_capacity - f.available_seats) / at.seat_capacity) * 100 AS occupancy_pct
                    FROM Flight f
                    JOIN Airplane_Type at ON f.type_id = at.type_id
               ) occupancy) AS avg_occupancy
    """
    result = execute_query(query)
    return result[0] if result else {}


def get_all_flights():
    query = """
        SELECT
            f.flight_id,
            f.flight_number,
            f.flight_date,
            a1.city AS origin,
            a1.airport_code AS origin_code,
            a2.city AS destination,
            a2.airport_code AS destination_code,
            f.departure_time,
            f.arrival_time,
            r.route_type,
            at.model_name AS aircraft,
            at.seat_capacity,
            f.available_seats,
            at.seat_capacity - f.available_seats AS booked_seats,
            ROUND(((at.seat_capacity - f.available_seats) / at.seat_capacity) * 100, 2) AS occupancy_pct,
            f.status
        FROM Flight f
        JOIN Route r ON f.route_id = r.route_id
        JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        JOIN Airplane_Type at ON f.type_id = at.type_id
        ORDER BY f.departure_time
    """
    return execute_query(query) or []


def get_available_flights():
    query = """
        SELECT
            f.flight_id,
            f.flight_number,
            f.flight_date,
            a1.city AS origin_city,
            a1.airport_code AS origin_code,
            a2.city AS destination_city,
            a2.airport_code AS destination_code,
            f.departure_time,
            f.arrival_time,
            f.available_seats,
            at.model_name AS aircraft
        FROM Flight f
        JOIN Route r ON f.route_id = r.route_id
        JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        JOIN Airplane_Type at ON f.type_id = at.type_id
        WHERE f.status = 'Scheduled'
          AND f.available_seats > 0
        ORDER BY f.departure_time
    """
    return execute_query(query) or []


def get_all_passengers():
    query = """
        SELECT
            p.passenger_id,
            CONCAT(p.first_name, ' ', p.last_name) AS full_name,
            p.gender,
            TIMESTAMPDIFF(YEAR, p.date_of_birth, CURDATE()) AS age,
            p.email,
            p.phone,
            p.passport_number,
            p.address,
            p.date_of_birth,
            c.country_name AS nationality
        FROM Passengers p
        JOIN Countries c ON p.nationality_country_id = c.country_id
        ORDER BY p.last_name, p.first_name
    """
    return execute_query(query) or []


def get_all_transactions():
    query = """
        SELECT
            t.transaction_id,
            t.booking_date,
            t.transaction_type,
            CONCAT(p.first_name, ' ', p.last_name) AS passenger_name,
            f.flight_number,
            CONCAT(a1.city, ' -> ', a2.city) AS route,
            af.class_type,
            t.seat_number,
            t.booking_status,
            t.payment_status,
            t.payment_method,
            t.charge_amount
        FROM Transactions t
        JOIN Passengers p ON t.passenger_id = p.passenger_id
        JOIN Flight f ON t.flight_id = f.flight_id
        JOIN Route r ON f.route_id = r.route_id
        JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        JOIN AirFare af ON t.fare_id = af.fare_id
        ORDER BY t.booking_date DESC
    """
    return execute_query(query) or []


def get_fares_for_flight(flight_id):
    query = """
        SELECT
            fare_id,
            class_type,
            charge_amount,
            tax_percentage,
            ROUND(charge_amount + (charge_amount * tax_percentage / 100), 2) AS total_amount,
            description,
            currency
        FROM AirFare
        WHERE flight_id = %s
        ORDER BY FIELD(class_type, 'Economy', 'Business', 'First')
    """
    return execute_query(query, (flight_id,)) or []


def get_all_countries():
    query = """
        SELECT country_id, country_name, country_code, region
        FROM Countries
        ORDER BY country_name
    """
    return execute_query(query) or []


def get_all_airports():
    query = """
        SELECT
            a.airport_id,
            a.airport_code,
            a.airport_name,
            a.city,
            a.state,
            c.country_name
        FROM Airport a
        JOIN Countries c ON a.country_id = c.country_id
        ORDER BY a.city
    """
    return execute_query(query) or []


def get_all_aircraft():
    query = """
        SELECT
            type_id,
            model_name,
            company,
            seat_capacity,
            max_takeoff_weight_kg,
            range_km
        FROM Airplane_Type
        ORDER BY company, model_name
    """
    return execute_query(query) or []


def get_all_routes():
    query = """
        SELECT
            r.route_id,
            CONCAT(a1.airport_code, ' - ', a2.airport_code) AS route,
            a1.city AS origin,
            a2.city AS destination,
            r.route_type,
            r.distance_km,
            r.duration_minutes
        FROM Route r
        JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        ORDER BY a1.city, a2.city
    """
    return execute_query(query) or []


def get_all_employees():
    query = """
        SELECT
            e.employee_id,
            CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
            e.role,
            e.email,
            e.phone,
            e.salary,
            a.airport_code,
            a.city AS airport_city
        FROM Employees e
        JOIN Airport a ON e.airport_id = a.airport_id
        ORDER BY e.role, e.last_name
    """
    return execute_query(query) or []


def get_revenue_by_class():
    query = """
        SELECT
            af.class_type,
            COUNT(t.transaction_id) AS tickets_sold,
            COALESCE(SUM(t.charge_amount), 0) AS revenue
        FROM AirFare af
        LEFT JOIN Transactions t ON af.fare_id = t.fare_id
            AND t.booking_status = 'Confirmed'
            AND t.payment_status = 'Paid'
        GROUP BY af.class_type
        ORDER BY revenue DESC
    """
    return execute_query(query) or []


def get_route_utilization():
    query = """
        SELECT
            CONCAT(a1.city, ' -> ', a2.city) AS route,
            COUNT(t.transaction_id) AS confirmed_bookings,
            COALESCE(SUM(t.charge_amount), 0) AS revenue
        FROM Route r
        JOIN Airport a1 ON r.origin_airport_id = a1.airport_id
        JOIN Airport a2 ON r.destination_airport_id = a2.airport_id
        LEFT JOIN Flight f ON f.route_id = r.route_id
        LEFT JOIN Transactions t ON t.flight_id = f.flight_id
            AND t.booking_status = 'Confirmed'
            AND t.payment_status = 'Paid'
        GROUP BY r.route_id, a1.city, a2.city
        ORDER BY revenue DESC, confirmed_bookings DESC
    """
    return execute_query(query) or []


def get_daily_revenue():
    query = """
        SELECT
            DATE(booking_date) AS booking_day,
            COUNT(*) AS transactions,
            SUM(CASE WHEN booking_status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed,
            COALESCE(SUM(CASE WHEN payment_status = 'Paid' THEN charge_amount ELSE 0 END), 0) AS revenue
        FROM Transactions
        GROUP BY DATE(booking_date)
        ORDER BY booking_day
    """
    return execute_query(query) or []


def get_booking_log():
    query = """
        SELECT
            bl.log_id,
            bl.transaction_id,
            bl.old_status,
            bl.new_status,
            bl.changed_at,
            bl.change_description
        FROM Booking_Log bl
        ORDER BY bl.changed_at DESC, bl.log_id DESC
        LIMIT 100
    """
    return execute_query(query) or []
