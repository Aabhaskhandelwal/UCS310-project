USE flight_management;

ALTER TABLE Countries
ADD CONSTRAINT uq_countries_code UNIQUE (country_code);

ALTER TABLE Airport
ADD CONSTRAINT uq_airport_code UNIQUE (airport_code);

ALTER TABLE Flight
ADD CONSTRAINT uq_flight_number UNIQUE (flight_number);

ALTER TABLE AirFare
ADD CONSTRAINT uq_flight_class UNIQUE (flight_id, class_type);

ALTER TABLE Passengers
ADD CONSTRAINT uq_passenger_passport UNIQUE (passport_number);

ALTER TABLE Employees
ADD CONSTRAINT uq_employee_email UNIQUE (email);

ALTER TABLE Airplane_Type
ADD CONSTRAINT chk_airplane_capacity CHECK (seat_capacity > 0);

ALTER TABLE Airplane_Type
ADD CONSTRAINT chk_airplane_weight CHECK (max_takeoff_weight_kg IS NULL OR max_takeoff_weight_kg > 0);

ALTER TABLE Airplane_Type
ADD CONSTRAINT chk_airplane_range CHECK (range_km IS NULL OR range_km > 0);

ALTER TABLE Route
ADD CONSTRAINT chk_route_distance CHECK (distance_km > 0);

ALTER TABLE Route
ADD CONSTRAINT chk_route_duration CHECK (duration_minutes > 0);

ALTER TABLE Route
ADD CONSTRAINT chk_route_airports CHECK (origin_airport_id <> destination_airport_id);

ALTER TABLE Flight
ADD CONSTRAINT chk_flight_seats CHECK (available_seats >= 0);

ALTER TABLE Flight
ADD CONSTRAINT chk_flight_times CHECK (departure_time < arrival_time);

ALTER TABLE AirFare
ADD CONSTRAINT chk_fare_charge CHECK (charge_amount > 0);

ALTER TABLE AirFare
ADD CONSTRAINT chk_fare_tax CHECK (tax_percentage >= 0 AND tax_percentage <= 100);

ALTER TABLE Employees
ADD CONSTRAINT chk_employee_salary CHECK (salary >= 0);

ALTER TABLE Transactions
ADD CONSTRAINT chk_transaction_charge CHECK (charge_amount IS NULL OR charge_amount >= 0);
