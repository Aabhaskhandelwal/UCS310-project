CREATE DATABASE IF NOT EXISTS flight_management;
USE flight_management;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Booking_Log;
DROP TABLE IF EXISTS Transactions;
DROP TABLE IF EXISTS AirFare;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Passengers;
DROP TABLE IF EXISTS Flight;
DROP TABLE IF EXISTS Route;
DROP TABLE IF EXISTS Airport;
DROP TABLE IF EXISTS Airplane_Type;
DROP TABLE IF EXISTS Countries;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE Countries (
    country_id INT AUTO_INCREMENT,
    country_code CHAR(3) NOT NULL,
    country_name VARCHAR(100) NOT NULL,
    region VARCHAR(60),
    PRIMARY KEY (country_id)
);

CREATE TABLE Airport (
    airport_id INT AUTO_INCREMENT,
    airport_code CHAR(3) NOT NULL,
    airport_name VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    country_id INT NOT NULL,
    PRIMARY KEY (airport_id),
    FOREIGN KEY (country_id) REFERENCES Countries(country_id)
);

CREATE TABLE Airplane_Type (
    type_id INT AUTO_INCREMENT,
    model_name VARCHAR(100) NOT NULL,
    company VARCHAR(100) NOT NULL,
    seat_capacity INT NOT NULL,
    max_takeoff_weight_kg INT,
    range_km INT,
    PRIMARY KEY (type_id)
);

CREATE TABLE Route (
    route_id INT AUTO_INCREMENT,
    origin_airport_id INT NOT NULL,
    destination_airport_id INT NOT NULL,
    route_type ENUM('Domestic', 'International') NOT NULL,
    distance_km INT NOT NULL,
    duration_minutes INT NOT NULL,
    PRIMARY KEY (route_id),
    FOREIGN KEY (origin_airport_id) REFERENCES Airport(airport_id),
    FOREIGN KEY (destination_airport_id) REFERENCES Airport(airport_id)
);

CREATE TABLE Flight (
    flight_id INT AUTO_INCREMENT,
    flight_number VARCHAR(12) NOT NULL,
    route_id INT NOT NULL,
    type_id INT NOT NULL,
    flight_date DATE NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    available_seats INT NOT NULL,
    status ENUM('Scheduled', 'Delayed', 'Cancelled', 'Completed') DEFAULT 'Scheduled',
    PRIMARY KEY (flight_id),
    FOREIGN KEY (route_id) REFERENCES Route(route_id),
    FOREIGN KEY (type_id) REFERENCES Airplane_Type(type_id)
);

CREATE TABLE AirFare (
    fare_id INT AUTO_INCREMENT,
    flight_id INT NOT NULL,
    class_type ENUM('Economy', 'Business', 'First') NOT NULL,
    charge_amount DECIMAL(10,2) NOT NULL,
    tax_percentage DECIMAL(5,2) DEFAULT 18.00,
    description VARCHAR(150),
    currency CHAR(3) DEFAULT 'INR',
    PRIMARY KEY (fare_id),
    FOREIGN KEY (flight_id) REFERENCES Flight(flight_id)
);

CREATE TABLE Passengers (
    passenger_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    address VARCHAR(200),
    gender ENUM('Male', 'Female', 'Other') DEFAULT 'Other',
    email VARCHAR(100),
    phone VARCHAR(20),
    passport_number VARCHAR(20) NOT NULL,
    date_of_birth DATE NOT NULL,
    nationality_country_id INT NOT NULL,
    PRIMARY KEY (passenger_id),
    FOREIGN KEY (nationality_country_id) REFERENCES Countries(country_id)
);

CREATE TABLE Employees (
    employee_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    address VARCHAR(200),
    role ENUM('Pilot', 'Co-Pilot', 'Cabin Crew', 'Ground Staff', 'Manager') NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    date_of_birth DATE,
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    airport_id INT NOT NULL,
    PRIMARY KEY (employee_id),
    FOREIGN KEY (airport_id) REFERENCES Airport(airport_id)
);

CREATE TABLE Transactions (
    transaction_id INT AUTO_INCREMENT,
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    departure_date DATE,
    transaction_type ENUM('Booking', 'Cancellation', 'Refund') DEFAULT 'Booking',
    employee_id INT,
    passenger_id INT NOT NULL,
    flight_id INT NOT NULL,
    fare_id INT NOT NULL,
    seat_number VARCHAR(6) NOT NULL,
    booking_status ENUM('Confirmed', 'Pending', 'Cancelled') DEFAULT 'Pending',
    payment_status ENUM('Paid', 'Unpaid', 'Refunded') DEFAULT 'Unpaid',
    payment_method ENUM('Card', 'UPI', 'NetBanking', 'Cash') DEFAULT 'Card',
    charge_amount DECIMAL(10,2),
    PRIMARY KEY (transaction_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES Flight(flight_id),
    FOREIGN KEY (fare_id) REFERENCES AirFare(fare_id)
);

CREATE TABLE Booking_Log (
    log_id INT AUTO_INCREMENT,
    transaction_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    change_description VARCHAR(250),
    PRIMARY KEY (log_id),
    FOREIGN KEY (transaction_id) REFERENCES Transactions(transaction_id)
);
