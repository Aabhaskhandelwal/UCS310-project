"""
Write/service helpers for the Flight Management System.
Booking logic is delegated to stored procedures; direct inserts are used only
for simple master-data forms.
"""

from datetime import date

from mysql.connector import Error

from app.db import call_procedure, get_connection


MIN_PASSENGER_AGE = 18


def latest_allowed_dob():
    today = date.today()
    try:
        return today.replace(year=today.year - MIN_PASSENGER_AGE)
    except ValueError:
        return today.replace(year=today.year - MIN_PASSENGER_AGE, day=28)


def book_ticket(passenger_id, flight_id, fare_id, seat_number):
    args = (passenger_id, flight_id, fare_id, seat_number, 0, "")
    result = call_procedure("book_ticket", args)

    if not result or not result[0]:
        return None, "Database error occurred"

    result_args, _ = result
    return result_args[4], result_args[5]


def cancel_booking(transaction_id):
    args = (transaction_id, "Cancelled", "")
    result = call_procedure("update_booking_status", args)

    if not result or not result[0]:
        return "Database error occurred"

    result_args, _ = result
    return result_args[2]


def add_passenger(
    first_name,
    last_name,
    email,
    phone,
    passport,
    dob,
    country_id,
    address="",
    gender="Other",
):
    if dob and dob > latest_allowed_dob():
        return None

    conn = get_connection()
    if conn is None:
        return None

    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO Passengers (
                first_name,
                last_name,
                address,
                gender,
                email,
                phone,
                passport_number,
                date_of_birth,
                nationality_country_id
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
            """,
            (
                first_name,
                last_name,
                address,
                gender,
                email,
                phone,
                passport,
                dob,
                country_id,
            ),
        )
        conn.commit()
        return cursor.lastrowid
    except Error as exc:
        conn.rollback()
        print(f"Error adding passenger: {exc}")
        return None
    finally:
        if conn.is_connected():
            cursor.close()
            conn.close()


def add_employee(
    first_name,
    last_name,
    role,
    email,
    phone,
    hire_date,
    salary,
    airport_id,
    address="",
    dob=None,
):
    conn = get_connection()
    if conn is None:
        return None

    try:
        cursor = conn.cursor()
        cursor.execute(
            """
            INSERT INTO Employees (
                first_name,
                last_name,
                address,
                role,
                email,
                phone,
                date_of_birth,
                hire_date,
                salary,
                airport_id
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            """,
            (
                first_name,
                last_name,
                address,
                role,
                email,
                phone,
                dob,
                hire_date,
                salary,
                airport_id,
            ),
        )
        conn.commit()
        return cursor.lastrowid
    except Error as exc:
        conn.rollback()
        print(f"Error adding employee: {exc}")
        return None
    finally:
        if conn.is_connected():
            cursor.close()
            conn.close()
