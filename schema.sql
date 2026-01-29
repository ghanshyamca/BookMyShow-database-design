-- ============================================================================
-- BookMyShow Database Schema
-- ============================================================================
-- This database design follows 1NF, 2NF, 3NF, and BCNF normalization rules
-- ============================================================================

-- Drop tables if they exist (in reverse order of dependencies)
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Seats;
DROP TABLE IF EXISTS Shows;
DROP TABLE IF EXISTS Screens;
DROP TABLE IF EXISTS Theatres;
DROP TABLE IF EXISTS Movies;
DROP TABLE IF EXISTS Cities;
DROP TABLE IF EXISTS SeatTypes;

-- ============================================================================
-- ENTITY: Cities
-- ============================================================================
-- Stores information about cities where theatres are located
-- Attributes: city_id (PK), city_name, state, country
-- ============================================================================

CREATE TABLE Cities (
    city_id INT PRIMARY KEY AUTO_INCREMENT,
    city_name VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'India',
    UNIQUE KEY unique_city (city_name, state, country)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Movies
-- ============================================================================
-- Stores information about movies
-- Attributes: movie_id (PK), title, description, duration_minutes, 
--             language, genre, release_date, rating
-- ============================================================================

CREATE TABLE Movies (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    duration_minutes INT NOT NULL,
    language VARCHAR(50) NOT NULL,
    genre VARCHAR(100),
    release_date DATE NOT NULL,
    rating VARCHAR(10),
    INDEX idx_title (title),
    INDEX idx_release_date (release_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Theatres
-- ============================================================================
-- Stores information about theatres/cinemas
-- Attributes: theatre_id (PK), theatre_name, address, city_id (FK), 
--             phone, total_screens
-- ============================================================================

CREATE TABLE Theatres (
    theatre_id INT PRIMARY KEY AUTO_INCREMENT,
    theatre_name VARCHAR(255) NOT NULL,
    address TEXT NOT NULL,
    city_id INT NOT NULL,
    phone VARCHAR(15),
    total_screens INT NOT NULL DEFAULT 1,
    FOREIGN KEY (city_id) REFERENCES Cities(city_id) ON DELETE RESTRICT,
    INDEX idx_city (city_id),
    INDEX idx_theatre_name (theatre_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Screens
-- ============================================================================
-- Stores information about individual screens within a theatre
-- Attributes: screen_id (PK), screen_name, theatre_id (FK), 
--             total_seats, screen_type
-- ============================================================================

CREATE TABLE Screens (
    screen_id INT PRIMARY KEY AUTO_INCREMENT,
    screen_name VARCHAR(50) NOT NULL,
    theatre_id INT NOT NULL,
    total_seats INT NOT NULL,
    screen_type VARCHAR(50) DEFAULT 'Regular', -- Regular, IMAX, 3D, 4DX, etc.
    FOREIGN KEY (theatre_id) REFERENCES Theatres(theatre_id) ON DELETE CASCADE,
    INDEX idx_theatre (theatre_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Shows
-- ============================================================================
-- Stores information about movie shows/screenings
-- Attributes: show_id (PK), movie_id (FK), screen_id (FK), show_date, 
--             show_time, price, available_seats, show_type
-- ============================================================================

CREATE TABLE Shows (
    show_id INT PRIMARY KEY AUTO_INCREMENT,
    movie_id INT NOT NULL,
    screen_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    available_seats INT NOT NULL,
    show_type VARCHAR(50) DEFAULT 'Regular', -- Regular, 3D, IMAX, etc.
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id) ON DELETE RESTRICT,
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id) ON DELETE CASCADE,
    INDEX idx_show_date (show_date),
    INDEX idx_movie (movie_id),
    INDEX idx_screen (screen_id),
    INDEX idx_date_screen (show_date, screen_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: SeatTypes
-- ============================================================================
-- Stores different types of seats with pricing modifiers
-- Attributes: seat_type_id (PK), type_name, price_multiplier
-- ============================================================================

CREATE TABLE SeatTypes (
    seat_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    price_multiplier DECIMAL(3, 2) NOT NULL DEFAULT 1.00,
    description VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Seats
-- ============================================================================
-- Stores individual seat information for each screen
-- Attributes: seat_id (PK), screen_id (FK), seat_number, row_name, 
--             seat_type_id (FK)
-- ============================================================================

CREATE TABLE Seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    screen_id INT NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    row_name VARCHAR(5) NOT NULL,
    seat_type_id INT NOT NULL,
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id) ON DELETE CASCADE,
    FOREIGN KEY (seat_type_id) REFERENCES SeatTypes(seat_type_id) ON DELETE RESTRICT,
    UNIQUE KEY unique_seat (screen_id, row_name, seat_number),
    INDEX idx_screen (screen_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- ENTITY: Bookings
-- ============================================================================
-- Stores booking/ticket information
-- Attributes: booking_id (PK), show_id (FK), seat_id (FK), booking_date, 
--             customer_name, customer_email, customer_phone, status, total_price
-- ============================================================================

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    show_id INT NOT NULL,
    seat_id INT NOT NULL,
    booking_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    customer_name VARCHAR(255) NOT NULL,
    customer_email VARCHAR(255) NOT NULL,
    customer_phone VARCHAR(15) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED', -- CONFIRMED, CANCELLED, PENDING
    total_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (show_id) REFERENCES Shows(show_id) ON DELETE RESTRICT,
    FOREIGN KEY (seat_id) REFERENCES Seats(seat_id) ON DELETE RESTRICT,
    UNIQUE KEY unique_show_seat (show_id, seat_id),
    INDEX idx_show (show_id),
    INDEX idx_customer_email (customer_email),
    INDEX idx_booking_date (booking_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- SAMPLE DATA INSERTION
-- ============================================================================

-- Insert Cities
INSERT INTO Cities (city_name, state, country) VALUES
('Mumbai', 'Maharashtra', 'India'),
('Bangalore', 'Karnataka', 'India'),
('Delhi', 'Delhi', 'India'),
('Chennai', 'Tamil Nadu', 'India'),
('Pune', 'Maharashtra', 'India');

-- Insert Movies
INSERT INTO Movies (title, description, duration_minutes, language, genre, release_date, rating) VALUES
('Pathaan', 'An action thriller featuring a RAW agent', 146, 'Hindi', 'Action/Thriller', '2023-01-25', 'UA'),
('RRR', 'A fictional story about two Indian revolutionaries', 187, 'Telugu', 'Action/Drama', '2022-03-25', 'UA'),
('Jawan', 'A high-octane action thriller', 169, 'Hindi', 'Action/Thriller', '2023-09-07', 'UA'),
('Ponniyin Selvan 2', 'Historical drama based on the classic Tamil novel', 164, 'Tamil', 'Historical/Drama', '2023-04-28', 'U'),
('The Kerala Story', 'A controversial drama film', 138, 'Hindi', 'Drama', '2023-05-05', 'A');

-- Insert Theatres
INSERT INTO Theatres (theatre_name, address, city_id, phone, total_screens) VALUES
('PVR Phoenix Mills', 'High Street Phoenix, Lower Parel', 1, '022-66529999', 8),
('INOX Garuda Mall', 'Magrath Road, Bangalore', 2, '080-41512345', 6),
('Cinepolis DLF Place', 'Saket, New Delhi', 3, '011-40525252', 5),
('PVR IMAX Forum Mall', 'Koramangala, Bangalore', 2, '080-67829999', 4),
('PVR Phoenix Market City', 'Viman Nagar, Pune', 5, '020-67129999', 7);

-- Insert Screens
INSERT INTO Screens (screen_name, theatre_id, total_seats, screen_type) VALUES
('Screen 1', 1, 200, 'Regular'),
('Screen 2', 1, 180, 'Regular'),
('Screen 3', 1, 250, 'IMAX'),
('Screen 1', 2, 150, 'Regular'),
('Screen 2', 2, 170, '3D'),
('Screen 1', 3, 160, 'Regular'),
('Screen 2', 3, 200, '4DX'),
('Screen 1', 4, 300, 'IMAX'),
('Screen 1', 5, 190, 'Regular'),
('Screen 2', 5, 220, '3D');

-- Insert Seat Types
INSERT INTO SeatTypes (type_name, price_multiplier, description) VALUES
('Regular', 1.00, 'Standard seating'),
('Premium', 1.50, 'Premium seating with extra legroom'),
('Recliner', 2.00, 'Luxury recliner seats'),
('Couple', 1.75, 'Couple seats');

-- Insert Sample Seats for Screen 1 of Theatre 1 (PVR Phoenix Mills)
INSERT INTO Seats (screen_id, seat_number, row_name, seat_type_id) VALUES
-- Row A - Regular seats
(1, '1', 'A', 1), (1, '2', 'A', 1), (1, '3', 'A', 1), (1, '4', 'A', 1), (1, '5', 'A', 1),
(1, '6', 'A', 1), (1, '7', 'A', 1), (1, '8', 'A', 1), (1, '9', 'A', 1), (1, '10', 'A', 1),
-- Row B - Regular seats
(1, '1', 'B', 1), (1, '2', 'B', 1), (1, '3', 'B', 1), (1, '4', 'B', 1), (1, '5', 'B', 1),
(1, '6', 'B', 1), (1, '7', 'B', 1), (1, '8', 'B', 1), (1, '9', 'B', 1), (1, '10', 'B', 1),
-- Row C - Premium seats
(1, '1', 'C', 2), (1, '2', 'C', 2), (1, '3', 'C', 2), (1, '4', 'C', 2), (1, '5', 'C', 2),
(1, '6', 'C', 2), (1, '7', 'C', 2), (1, '8', 'C', 2), (1, '9', 'C', 2), (1, '10', 'C', 2),
-- Row D - Recliner seats
(1, '1', 'D', 3), (1, '2', 'D', 3), (1, '3', 'D', 3), (1, '4', 'D', 3), (1, '5', 'D', 3);

-- Insert Shows for the next 7 days
-- Theatre 1, Screen 1 - Pathaan
INSERT INTO Shows (movie_id, screen_id, show_date, show_time, price, available_seats, show_type) VALUES
(1, 1, '2026-01-29', '10:00:00', 250.00, 200, 'Regular'),
(1, 1, '2026-01-29', '13:30:00', 300.00, 200, 'Regular'),
(1, 1, '2026-01-29', '17:00:00', 350.00, 200, 'Regular'),
(1, 1, '2026-01-29', '20:30:00', 400.00, 200, 'Regular'),

(1, 1, '2026-01-30', '10:00:00', 250.00, 200, 'Regular'),
(1, 1, '2026-01-30', '13:30:00', 300.00, 200, 'Regular'),
(1, 1, '2026-01-30', '17:00:00', 350.00, 200, 'Regular'),
(1, 1, '2026-01-30', '20:30:00', 400.00, 200, 'Regular'),

(1, 1, '2026-01-31', '10:00:00', 250.00, 200, 'Regular'),
(1, 1, '2026-01-31', '13:30:00', 300.00, 200, 'Regular'),
(1, 1, '2026-01-31', '17:00:00', 350.00, 200, 'Regular'),
(1, 1, '2026-01-31', '20:30:00', 400.00, 200, 'Regular');

-- Theatre 1, Screen 2 - RRR
INSERT INTO Shows (movie_id, screen_id, show_date, show_time, price, available_seats, show_type) VALUES
(2, 2, '2026-01-29', '11:00:00', 280.00, 180, 'Regular'),
(2, 2, '2026-01-29', '15:00:00', 320.00, 180, 'Regular'),
(2, 2, '2026-01-29', '19:00:00', 380.00, 180, 'Regular'),

(2, 2, '2026-01-30', '11:00:00', 280.00, 180, 'Regular'),
(2, 2, '2026-01-30', '15:00:00', 320.00, 180, 'Regular'),
(2, 2, '2026-01-30', '19:00:00', 380.00, 180, 'Regular');

-- Theatre 1, Screen 3 - Jawan (IMAX)
INSERT INTO Shows (movie_id, screen_id, show_date, show_time, price, available_seats, show_type) VALUES
(3, 3, '2026-01-29', '12:00:00', 450.00, 250, 'IMAX'),
(3, 3, '2026-01-29', '16:00:00', 500.00, 250, 'IMAX'),
(3, 3, '2026-01-29', '20:00:00', 550.00, 250, 'IMAX'),

(3, 3, '2026-01-30', '12:00:00', 450.00, 250, 'IMAX'),
(3, 3, '2026-01-30', '16:00:00', 500.00, 250, 'IMAX'),
(3, 3, '2026-01-30', '20:00:00', 550.00, 250, 'IMAX');

-- Theatre 2 (INOX Garuda Mall), Screen 1 - Ponniyin Selvan 2
INSERT INTO Shows (movie_id, screen_id, show_date, show_time, price, available_seats, show_type) VALUES
(4, 4, '2026-01-29', '10:30:00', 220.00, 150, 'Regular'),
(4, 4, '2026-01-29', '14:30:00', 260.00, 150, 'Regular'),
(4, 4, '2026-01-29', '18:30:00', 300.00, 150, 'Regular'),

(4, 4, '2026-01-30', '10:30:00', 220.00, 150, 'Regular'),
(4, 4, '2026-01-30', '14:30:00', 260.00, 150, 'Regular'),
(4, 4, '2026-01-30', '18:30:00', 300.00, 150, 'Regular');

-- Theatre 2, Screen 2 - The Kerala Story (3D)
INSERT INTO Shows (movie_id, screen_id, show_date, show_time, price, available_seats, show_type) VALUES
(5, 5, '2026-01-29', '11:30:00', 300.00, 170, '3D'),
(5, 5, '2026-01-29', '15:30:00', 350.00, 170, '3D'),
(5, 5, '2026-01-29', '19:30:00', 400.00, 170, '3D'),

(5, 5, '2026-01-30', '11:30:00', 300.00, 170, '3D'),
(5, 5, '2026-01-30', '15:30:00', 350.00, 170, '3D'),
(5, 5, '2026-01-30', '19:30:00', 400.00, 170, '3D');

-- Insert Sample Bookings
INSERT INTO Bookings (show_id, seat_id, customer_name, customer_email, customer_phone, status, total_price) VALUES
(1, 1, 'Rahul Sharma', 'rahul.sharma@email.com', '9876543210', 'CONFIRMED', 250.00),
(1, 2, 'Priya Gupta', 'priya.gupta@email.com', '9876543211', 'CONFIRMED', 250.00),
(1, 3, 'Amit Patel', 'amit.patel@email.com', '9876543212', 'CONFIRMED', 250.00),
(2, 4, 'Sneha Reddy', 'sneha.reddy@email.com', '9876543213', 'CONFIRMED', 300.00),
(2, 5, 'Vikram Singh', 'vikram.singh@email.com', '9876543214', 'CONFIRMED', 300.00),
(3, 6, 'Anjali Mehta', 'anjali.mehta@email.com', '9876543215', 'CONFIRMED', 350.00),
(4, 7, 'Karan Verma', 'karan.verma@email.com', '9876543216', 'CANCELLED', 400.00),
(5, 8, 'Neha Jain', 'neha.jain@email.com', '9876543217', 'CONFIRMED', 250.00);

-- ============================================================================
-- DATA VERIFICATION QUERIES
-- ============================================================================

-- Show sample data from each table
SELECT 'Cities Table' AS TableName;
SELECT * FROM Cities LIMIT 5;

SELECT 'Movies Table' AS TableName;
SELECT * FROM Movies LIMIT 5;

SELECT 'Theatres Table' AS TableName;
SELECT * FROM Theatres LIMIT 5;

SELECT 'Screens Table' AS TableName;
SELECT * FROM Screens LIMIT 5;

SELECT 'Shows Table' AS TableName;
SELECT * FROM Shows LIMIT 10;
