USE flight_management;

INSERT INTO Countries (country_code, country_name, region) VALUES
('IND', 'India', 'South Asia'),
('USA', 'United States', 'North America'),
('GBR', 'United Kingdom', 'Europe'),
('ARE', 'United Arab Emirates', 'Middle East'),
('SGP', 'Singapore', 'Southeast Asia'),
('JPN', 'Japan', 'East Asia'),
('AUS', 'Australia', 'Oceania'),
('DEU', 'Germany', 'Europe');

INSERT INTO Airport (airport_code, airport_name, city, state, country_id) VALUES
('DEL', 'Indira Gandhi International Airport', 'New Delhi', 'Delhi', 1),
('BOM', 'Chhatrapati Shivaji Maharaj International Airport', 'Mumbai', 'Maharashtra', 1),
('BLR', 'Kempegowda International Airport', 'Bengaluru', 'Karnataka', 1),
('JFK', 'John F. Kennedy International Airport', 'New York', 'New York', 2),
('LHR', 'Heathrow Airport', 'London', 'England', 3),
('DXB', 'Dubai International Airport', 'Dubai', 'Dubai', 4),
('SIN', 'Changi Airport', 'Singapore', 'Singapore', 5),
('NRT', 'Narita International Airport', 'Tokyo', 'Chiba', 6),
('SYD', 'Sydney Airport', 'Sydney', 'New South Wales', 7),
('FRA', 'Frankfurt Airport', 'Frankfurt', 'Hesse', 8);

INSERT INTO Airplane_Type (model_name, company, seat_capacity, max_takeoff_weight_kg, range_km) VALUES
('Boeing 737-800', 'Boeing', 189, 79015, 5765),
('Airbus A320neo', 'Airbus', 180, 79000, 6300),
('Boeing 777-300ER', 'Boeing', 396, 351534, 13650),
('Airbus A380-800', 'Airbus', 555, 575000, 15200),
('Boeing 787-9 Dreamliner', 'Boeing', 296, 254011, 14140),
('Airbus A350-900', 'Airbus', 325, 280000, 15000);

INSERT INTO Route (origin_airport_id, destination_airport_id, route_type, distance_km, duration_minutes) VALUES
(1, 2, 'Domestic', 1148, 130),
(1, 3, 'Domestic', 1740, 165),
(2, 6, 'International', 2850, 240),
(1, 5, 'International', 6704, 540),
(1, 4, 'International', 11764, 960),
(6, 7, 'International', 5849, 420),
(7, 8, 'International', 5312, 420),
(5, 10, 'International', 660, 90),
(3, 7, 'International', 3917, 330),
(8, 9, 'International', 7826, 600);

INSERT INTO Flight (
    flight_number, route_id, type_id, flight_date,
    departure_time, arrival_time, available_seats, status
) VALUES
('AI-101', 1, 1, '2026-05-10', '2026-05-10 06:00:00', '2026-05-10 08:10:00', 189, 'Scheduled'),
('AI-202', 2, 2, '2026-05-10', '2026-05-10 09:30:00', '2026-05-10 12:15:00', 180, 'Scheduled'),
('EK-501', 3, 3, '2026-05-11', '2026-05-11 14:00:00', '2026-05-11 18:00:00', 396, 'Scheduled'),
('BA-143', 4, 5, '2026-05-12', '2026-05-12 01:30:00', '2026-05-12 10:30:00', 296, 'Scheduled'),
('AI-111', 5, 3, '2026-05-13', '2026-05-13 03:00:00', '2026-05-13 19:00:00', 396, 'Scheduled'),
('EK-405', 6, 4, '2026-05-14', '2026-05-14 08:00:00', '2026-05-14 15:00:00', 555, 'Scheduled'),
('SQ-012', 7, 5, '2026-05-15', '2026-05-15 10:00:00', '2026-05-15 17:00:00', 296, 'Scheduled'),
('LH-901', 8, 2, '2026-05-16', '2026-05-16 12:00:00', '2026-05-16 13:30:00', 180, 'Scheduled'),
('AI-505', 9, 1, '2026-05-17', '2026-05-17 05:00:00', '2026-05-17 10:30:00', 189, 'Scheduled'),
('QF-022', 10, 5, '2026-05-18', '2026-05-18 23:00:00', '2026-05-19 09:00:00', 296, 'Scheduled'),
('AI-102', 1, 2, '2026-05-19', '2026-05-19 18:00:00', '2026-05-19 20:10:00', 180, 'Scheduled'),
('EK-502', 3, 3, '2026-05-20', '2026-05-20 02:00:00', '2026-05-20 06:00:00', 396, 'Scheduled');

INSERT INTO AirFare (flight_id, class_type, charge_amount, tax_percentage, description, currency) VALUES
(1, 'Economy', 4500.00, 18.00, 'Standard domestic fare', 'INR'),
(1, 'Business', 12000.00, 18.00, 'Priority domestic fare', 'INR'),
(2, 'Economy', 5200.00, 18.00, 'Standard domestic fare', 'INR'),
(2, 'Business', 14000.00, 18.00, 'Priority domestic fare', 'INR'),
(3, 'Economy', 15000.00, 18.00, 'Mumbai to Dubai economy', 'INR'),
(3, 'Business', 45000.00, 18.00, 'Mumbai to Dubai business', 'INR'),
(3, 'First', 85000.00, 18.00, 'Mumbai to Dubai first', 'INR'),
(4, 'Economy', 35000.00, 18.00, 'Delhi to London economy', 'INR'),
(4, 'Business', 95000.00, 18.00, 'Delhi to London business', 'INR'),
(4, 'First', 180000.00, 18.00, 'Delhi to London first', 'INR'),
(5, 'Economy', 42000.00, 18.00, 'Delhi to New York economy', 'INR'),
(5, 'Business', 120000.00, 18.00, 'Delhi to New York business', 'INR'),
(6, 'Economy', 22000.00, 18.00, 'Dubai to Singapore economy', 'INR'),
(6, 'Business', 60000.00, 18.00, 'Dubai to Singapore business', 'INR'),
(7, 'Economy', 25000.00, 18.00, 'Singapore to Tokyo economy', 'INR'),
(7, 'Business', 70000.00, 18.00, 'Singapore to Tokyo business', 'INR'),
(8, 'Economy', 8000.00, 18.00, 'London to Frankfurt economy', 'INR'),
(8, 'Business', 22000.00, 18.00, 'London to Frankfurt business', 'INR'),
(9, 'Economy', 12000.00, 18.00, 'Bengaluru to Singapore economy', 'INR'),
(9, 'Business', 35000.00, 18.00, 'Bengaluru to Singapore business', 'INR'),
(10, 'Economy', 38000.00, 18.00, 'Tokyo to Sydney economy', 'INR'),
(10, 'Business', 100000.00, 18.00, 'Tokyo to Sydney business', 'INR'),
(11, 'Economy', 4800.00, 18.00, 'Evening Delhi to Mumbai fare', 'INR'),
(11, 'Business', 13000.00, 18.00, 'Evening premium fare', 'INR'),
(12, 'Economy', 15500.00, 18.00, 'Overnight Dubai economy', 'INR'),
(12, 'Business', 46000.00, 18.00, 'Overnight Dubai business', 'INR');

INSERT INTO Employees (
    first_name, last_name, address, role, email, phone,
    date_of_birth, hire_date, salary, airport_id
) VALUES
('Rajesh', 'Kumar', 'Dwarka, New Delhi', 'Pilot', 'rajesh.kumar@flightops.com', '9876543001', '1982-03-15', '2018-03-15', 250000.00, 1),
('Sneha', 'Iyer', 'Vasant Kunj, New Delhi', 'Co-Pilot', 'sneha.iyer@flightops.com', '9876543002', '1988-07-01', '2020-07-01', 180000.00, 1),
('Amit', 'Sharma', 'Rohini, New Delhi', 'Cabin Crew', 'amit.sharma@flightops.com', '9876543003', '1995-01-10', '2021-01-10', 45000.00, 1),
('Priya', 'Nair', 'Andheri, Mumbai', 'Cabin Crew', 'priya.nair@flightops.com', '9876543004', '1994-06-20', '2021-06-20', 42000.00, 2),
('Vikram', 'Singh', 'Bandra, Mumbai', 'Ground Staff', 'vikram.singh@flightops.com', '9876543005', '1990-11-05', '2019-11-05', 35000.00, 2),
('Anita', 'Das', 'Connaught Place, New Delhi', 'Manager', 'anita.das@flightops.com', '9876543006', '1978-08-12', '2015-08-12', 120000.00, 1),
('James', 'Wilson', 'Hounslow, London', 'Pilot', 'james.wilson@flightops.com', '4423456001', '1980-04-22', '2017-04-22', 300000.00, 5),
('Sarah', 'Brown', 'Ealing, London', 'Cabin Crew', 'sarah.brown@flightops.com', '4423456002', '1996-02-14', '2022-02-14', 52000.00, 5),
('Ahmed', 'Hassan', 'Deira, Dubai', 'Ground Staff', 'ahmed.hassan@flightops.com', '9714567001', '1991-09-30', '2020-09-30', 40000.00, 6),
('Li', 'Wei', 'Tampines, Singapore', 'Manager', 'li.wei@flightops.com', '6512345001', '1984-12-01', '2016-12-01', 135000.00, 7);

INSERT INTO Passengers (
    first_name, last_name, address, gender, email, phone,
    passport_number, date_of_birth, nationality_country_id
) VALUES
('Rahul', 'Sharma', 'Karol Bagh, New Delhi', 'Male', 'rahul.sharma@email.com', '9876543210', 'P10001001', '1995-03-15', 1),
('Priya', 'Patel', 'Navrangpura, Ahmedabad', 'Female', 'priya.patel@email.com', '9876543211', 'P10001002', '1998-07-22', 1),
('Amit', 'Kumar', 'Indiranagar, Bengaluru', 'Male', 'amit.kumar@email.com', '9876543212', 'P10001003', '1992-11-08', 1),
('Neha', 'Gupta', 'Sector 17, Chandigarh', 'Female', 'neha.gupta@email.com', '9876543213', 'P10001004', '2000-01-30', 1),
('Arjun', 'Reddy', 'Madhapur, Hyderabad', 'Male', 'arjun.reddy@email.com', '9876543214', 'P10001005', '1988-05-12', 1),
('John', 'Smith', 'Queens, New York', 'Male', 'john.smith@email.com', '1234567890', 'US5001001', '1985-09-20', 2),
('Emma', 'Johnson', 'Brooklyn, New York', 'Female', 'emma.j@email.com', '1234567891', 'US5001002', '1993-12-05', 2),
('Mohammed', 'Ali', 'Jumeirah, Dubai', 'Male', 'mo.ali@email.com', '9714567890', 'AE3001001', '1990-06-18', 4),
('Yuki', 'Tanaka', 'Shinjuku, Tokyo', 'Female', 'yuki.t@email.com', '8134567890', 'JP7001001', '1997-04-25', 6),
('Sarah', 'Williams', 'Parramatta, Sydney', 'Female', 'sarah.w@email.com', '6112345678', 'AU8001001', '1991-08-14', 7),
('Deepak', 'Verma', 'Janakpuri, New Delhi', 'Male', 'deepak.v@email.com', '9876543215', 'P10001006', '1994-02-28', 1),
('Kavya', 'Menon', 'Kochi, Kerala', 'Female', 'kavya.m@email.com', '9876543216', 'P10001007', '1999-10-10', 1);

INSERT INTO Transactions (
    booking_date, transaction_type, employee_id, passenger_id, flight_id, fare_id,
    seat_number, booking_status, payment_status, payment_method, charge_amount
) VALUES
('2026-05-01 10:30:00', 'Booking', 6, 1, 1, 1, '12A', 'Confirmed', 'Paid', 'UPI', NULL),
('2026-05-01 11:00:00', 'Booking', 6, 2, 1, 2, '2A', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-02 14:00:00', 'Booking', 5, 3, 3, 5, '22B', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-02 15:30:00', 'Booking', 5, 4, 3, 6, '4A', 'Confirmed', 'Paid', 'NetBanking', NULL),
('2026-05-03 09:00:00', 'Booking', 7, 5, 4, 8, '30C', 'Confirmed', 'Paid', 'UPI', NULL),
('2026-05-03 10:15:00', 'Booking', 6, 6, 5, 11, '18A', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-03 11:00:00', 'Booking', 6, 7, 5, 12, '3B', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-04 08:00:00', 'Booking', 9, 8, 6, 13, '25D', 'Confirmed', 'Paid', 'Cash', NULL),
('2026-05-04 16:00:00', 'Booking', 10, 9, 7, 15, '14A', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-05 20:00:00', 'Booking', 10, 10, 10, 21, '10B', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-05 07:00:00', 'Booking', 3, 11, 2, 3, '20A', 'Confirmed', 'Paid', 'UPI', NULL),
('2026-05-06 08:30:00', 'Booking', 3, 12, 9, 19, '8C', 'Pending', 'Unpaid', 'Card', NULL),
('2026-05-06 12:00:00', 'Booking', 7, 1, 4, 9, '5A', 'Confirmed', 'Paid', 'Card', NULL),
('2026-05-07 17:00:00', 'Booking', 6, 3, 11, 23, '15B', 'Pending', 'Unpaid', 'UPI', NULL),
('2026-05-08 01:00:00', 'Cancellation', 9, 5, 12, 25, '33A', 'Cancelled', 'Refunded', 'Card', NULL);
