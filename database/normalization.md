# Normalization Analysis - Flight Management System

This database is designed from the project synopsis as a DBMS-first airline operations system. It keeps 9 core operational tables and one supporting audit table for trigger logging.

Core tables:

- `Countries`
- `Airport`
- `Airplane_Type`
- `Route`
- `Flight`
- `AirFare`
- `Passengers`
- `Employees`
- `Transactions`

Supporting table:

- `Booking_Log`

## Functional Dependencies

### Countries

`country_id -> country_code, country_name, region`

`country_code -> country_name, region`

### Airport

`airport_id -> airport_code, airport_name, city, state, country_id`

`airport_code -> airport_name, city, state, country_id`

### Airplane_Type

`type_id -> model_name, company, seat_capacity, max_takeoff_weight_kg, range_km`

### Route

`route_id -> origin_airport_id, destination_airport_id, route_type, distance_km, duration_minutes`

### Flight

`flight_id -> flight_number, route_id, type_id, flight_date, departure_time, arrival_time, available_seats, status`

`flight_number -> route_id, type_id, flight_date, departure_time, arrival_time, available_seats, status`

### AirFare

`fare_id -> flight_id, class_type, charge_amount, tax_percentage, description, currency`

`flight_id, class_type -> charge_amount, tax_percentage, description, currency`

### Passengers

`passenger_id -> first_name, last_name, address, gender, email, phone, passport_number, date_of_birth, nationality_country_id`

`passport_number -> first_name, last_name, address, gender, email, phone, date_of_birth, nationality_country_id`

### Employees

`employee_id -> first_name, last_name, address, role, email, phone, date_of_birth, hire_date, salary, airport_id`

`email -> first_name, last_name, address, role, phone, date_of_birth, hire_date, salary, airport_id`

### Transactions

`transaction_id -> booking_date, departure_date, transaction_type, employee_id, passenger_id, flight_id, fare_id, seat_number, booking_status, payment_status, payment_method, charge_amount`

`charge_amount` is stored in `Transactions` as the actual amount charged at booking time. It is derived from `AirFare` during booking, but preserved historically because fares can change later.

## First Normal Form

The schema satisfies 1NF because every attribute is atomic:

- Passenger and employee names are split into first and last name.
- Airport location data is split into city, state, and country reference.
- Each table has a primary key.
- No column stores comma-separated lists or repeating groups.

## Second Normal Form

The schema satisfies 2NF because:

- Each core table uses a single-column primary key.
- Non-key attributes depend on the full primary key of their table.
- Fare-level attributes live in `AirFare`, route-level attributes live in `Route`, and country-level attributes live in `Countries`.

The only composite business determinant is `(flight_id, class_type)` in `AirFare`, which is enforced as unique. Its dependent attributes (`charge_amount`, `tax_percentage`, `description`, `currency`) belong to the fare assignment for that flight and class.

## Third Normal Form

The schema satisfies 3NF because non-key attributes do not depend on other non-key attributes:

- `Airport` stores only `country_id`; country name/code remain in `Countries`.
- `Flight` stores only `route_id` and `type_id`; route and aircraft details remain in their own tables.
- `Transactions` stores only foreign keys to passenger, flight, fare, and employee records.
- Passenger nationality is represented by `nationality_country_id`, avoiding repeated country names.
- Employee airport assignment is represented by `airport_id`, avoiding repeated airport details.

## Integrity Rules

Integrity is enforced through:

- Primary keys for entity identity.
- Foreign keys for relationships.
- Unique constraints on country code, airport code, flight number, passport number, employee email, and flight fare class.
- Check constraints for positive seats, fares, aircraft weight/range, route distance/duration, salary, and transaction amount.
- Triggers for seat availability, duplicate seat prevention, transaction fare calculation, and booking audit logging.
- Stored procedures for atomic booking, status updates, and cancellation workflows.

## Conclusion

The database is normalized up to Third Normal Form and supports the synopsis goals: centralized airline data, reliable booking transactions, fare calculation, payment tracking, and operational analytics.
