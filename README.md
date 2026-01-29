# BookMyShow Database Design Documentation

## Project Overview
This document provides a comprehensive database design for the BookMyShow ticketing platform, following proper normalization rules (1NF, 2NF, 3NF, and BCNF).

---

## Table of Contents
1. [Entities and Attributes](#entities-and-attributes)
2. [Entity-Relationship Diagram](#entity-relationship-diagram)
3. [Table Structures](#table-structures)
4. [Normalization Analysis](#normalization-analysis)
5. [Sample Data](#sample-data)
6. [Query Solutions](#query-solutions)

---

## Entities and Attributes

### 1. **Cities**
Stores information about cities where theatres are located.

**Attributes:**
- `city_id` (Primary Key) - Unique identifier for each city
- `city_name` - Name of the city
- `state` - State where city is located
- `country` - Country (default: India)

**Purpose:** Separate entity to avoid redundancy in theatre data.

---

### 2. **Movies**
Stores comprehensive information about movies.

**Attributes:**
- `movie_id` (Primary Key) - Unique identifier for each movie
- `title` - Movie title
- `description` - Brief description/synopsis
- `duration_minutes` - Movie duration in minutes
- `language` - Language of the movie
- `genre` - Genre/category
- `release_date` - Release date
- `rating` - Censor rating (U, UA, A)

**Purpose:** Central repository for movie information.

---

### 3. **Theatres**
Stores information about cinema halls/multiplexes.

**Attributes:**
- `theatre_id` (Primary Key) - Unique identifier for each theatre
- `theatre_name` - Name of the theatre
- `address` - Complete address
- `city_id` (Foreign Key) - References Cities table
- `phone` - Contact number
- `total_screens` - Number of screens in the theatre

**Purpose:** Represents physical theatre locations.

---

### 4. **Screens**
Stores information about individual screens within a theatre.

**Attributes:**
- `screen_id` (Primary Key) - Unique identifier for each screen
- `screen_name` - Screen name (e.g., "Screen 1", "IMAX")
- `theatre_id` (Foreign Key) - References Theatres table
- `total_seats` - Total seating capacity
- `screen_type` - Type of screen (Regular, IMAX, 3D, 4DX)

**Purpose:** Separates screen information from theatre (one theatre has multiple screens).

---

### 5. **Shows**
Stores information about movie screenings/shows.

**Attributes:**
- `show_id` (Primary Key) - Unique identifier for each show
- `movie_id` (Foreign Key) - References Movies table
- `screen_id` (Foreign Key) - References Screens table
- `show_date` - Date of the show
- `show_time` - Time of the show
- `price` - Base ticket price
- `available_seats` - Number of seats available
- `show_type` - Type of show (Regular, 3D, IMAX)

**Purpose:** Represents specific screenings of movies.

---

### 6. **SeatTypes**
Stores different categories of seats with pricing modifiers.

**Attributes:**
- `seat_type_id` (Primary Key) - Unique identifier for seat type
- `type_name` - Name of seat type (Regular, Premium, Recliner, Couple)
- `price_multiplier` - Price multiplier for this seat type
- `description` - Description of the seat type

**Purpose:** Allows flexible pricing based on seat category.

---

### 7. **Seats**
Stores individual seat information for each screen.

**Attributes:**
- `seat_id` (Primary Key) - Unique identifier for each seat
- `screen_id` (Foreign Key) - References Screens table
- `seat_number` - Seat number within the row
- `row_name` - Row identifier (A, B, C, etc.)
- `seat_type_id` (Foreign Key) - References SeatTypes table

**Purpose:** Represents individual seats in a screen layout.

---

### 8. **Bookings**
Stores ticket booking information.

**Attributes:**
- `booking_id` (Primary Key) - Unique identifier for each booking
- `show_id` (Foreign Key) - References Shows table
- `seat_id` (Foreign Key) - References Seats table
- `booking_date` - Date and time of booking
- `customer_name` - Name of the customer
- `customer_email` - Email address
- `customer_phone` - Phone number
- `status` - Booking status (CONFIRMED, CANCELLED, PENDING)
- `total_price` - Total price paid

**Purpose:** Tracks ticket bookings and customer information.

---

## Entity-Relationship Diagram

```
Cities (1) ────── (Many) Theatres
                          │
                          │ (1)
                          │
                          │ (Many)
                      Screens
                          │
                          │ (1)
                          ├──── (Many) Seats ────── (1) SeatTypes
                          │
                          │ (1)
                          │
                          │ (Many)
                       Shows ────── (1) Movies
                          │
                          │ (1)
                          │
                          │ (Many)
                      Bookings
```

**Relationships:**
- One City has Many Theatres (1:M)
- One Theatre has Many Screens (1:M)
- One Screen has Many Seats (1:M)
- One Screen has Many Shows (1:M)
- One Movie has Many Shows (1:M)
- One Show has Many Bookings (1:M)
- One Seat has Many Bookings (1:M)
- One SeatType applies to Many Seats (1:M)

---

## Table Structures

### Cities Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| city_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique city identifier |
| city_name | VARCHAR(100) | NOT NULL | Name of the city |
| state | VARCHAR(100) | NOT NULL | State name |
| country | VARCHAR(100) | NOT NULL, DEFAULT 'India' | Country name |

**Unique Constraint:** (city_name, state, country)

---

### Movies Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| movie_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique movie identifier |
| title | VARCHAR(255) | NOT NULL | Movie title |
| description | TEXT | | Movie synopsis |
| duration_minutes | INT | NOT NULL | Duration in minutes |
| language | VARCHAR(50) | NOT NULL | Movie language |
| genre | VARCHAR(100) | | Genre category |
| release_date | DATE | NOT NULL | Release date |
| rating | VARCHAR(10) | | Censor rating |

**Indexes:** title, release_date

---

### Theatres Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| theatre_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique theatre identifier |
| theatre_name | VARCHAR(255) | NOT NULL | Theatre name |
| address | TEXT | NOT NULL | Complete address |
| city_id | INT | NOT NULL, FOREIGN KEY | References Cities |
| phone | VARCHAR(15) | | Contact number |
| total_screens | INT | NOT NULL, DEFAULT 1 | Number of screens |

**Foreign Keys:** city_id → Cities(city_id)
**Indexes:** city_id, theatre_name

---

### Screens Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| screen_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique screen identifier |
| screen_name | VARCHAR(50) | NOT NULL | Screen name |
| theatre_id | INT | NOT NULL, FOREIGN KEY | References Theatres |
| total_seats | INT | NOT NULL | Seating capacity |
| screen_type | VARCHAR(50) | DEFAULT 'Regular' | Screen type |

**Foreign Keys:** theatre_id → Theatres(theatre_id) ON DELETE CASCADE
**Indexes:** theatre_id

---

### Shows Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| show_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique show identifier |
| movie_id | INT | NOT NULL, FOREIGN KEY | References Movies |
| screen_id | INT | NOT NULL, FOREIGN KEY | References Screens |
| show_date | DATE | NOT NULL | Show date |
| show_time | TIME | NOT NULL | Show time |
| price | DECIMAL(10,2) | NOT NULL | Base ticket price |
| available_seats | INT | NOT NULL | Available seats count |
| show_type | VARCHAR(50) | DEFAULT 'Regular' | Show type |

**Foreign Keys:** 
- movie_id → Movies(movie_id) ON DELETE RESTRICT
- screen_id → Screens(screen_id) ON DELETE CASCADE

**Indexes:** show_date, movie_id, screen_id, (show_date, screen_id)

---

### SeatTypes Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| seat_type_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique seat type identifier |
| type_name | VARCHAR(50) | NOT NULL, UNIQUE | Seat type name |
| price_multiplier | DECIMAL(3,2) | NOT NULL, DEFAULT 1.00 | Price multiplier |
| description | VARCHAR(255) | | Description |

---

### Seats Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| seat_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique seat identifier |
| screen_id | INT | NOT NULL, FOREIGN KEY | References Screens |
| seat_number | VARCHAR(10) | NOT NULL | Seat number |
| row_name | VARCHAR(5) | NOT NULL | Row identifier |
| seat_type_id | INT | NOT NULL, FOREIGN KEY | References SeatTypes |

**Foreign Keys:** 
- screen_id → Screens(screen_id) ON DELETE CASCADE
- seat_type_id → SeatTypes(seat_type_id) ON DELETE RESTRICT

**Unique Constraint:** (screen_id, row_name, seat_number)
**Indexes:** screen_id

---

### Bookings Table
| Column Name | Data Type | Constraints | Description |
|------------|-----------|-------------|-------------|
| booking_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique booking identifier |
| show_id | INT | NOT NULL, FOREIGN KEY | References Shows |
| seat_id | INT | NOT NULL, FOREIGN KEY | References Seats |
| booking_date | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | Booking timestamp |
| customer_name | VARCHAR(255) | NOT NULL | Customer name |
| customer_email | VARCHAR(255) | NOT NULL | Customer email |
| customer_phone | VARCHAR(15) | NOT NULL | Customer phone |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'CONFIRMED' | Booking status |
| total_price | DECIMAL(10,2) | NOT NULL | Total price |

**Foreign Keys:** 
- show_id → Shows(show_id) ON DELETE RESTRICT
- seat_id → Seats(seat_id) ON DELETE RESTRICT

**Unique Constraint:** (show_id, seat_id)
**Indexes:** show_id, customer_email, booking_date

---

## Normalization Analysis

### First Normal Form (1NF) ✓
- All tables have atomic (indivisible) values
- Each column contains values of a single type
- Each column has a unique name
- No repeating groups or arrays

**Example:** 
- Show timings are stored as separate records in the Shows table, not as comma-separated values
- Seats are stored individually, not as ranges

---

### Second Normal Form (2NF) ✓
- Already in 1NF
- All non-key attributes are fully functionally dependent on the primary key
- No partial dependencies

**Example:**
- Theatre information (name, address) depends entirely on theatre_id, not on partial keys
- Movie details depend only on movie_id
- Show details (date, time, price) depend on the complete show_id

---

### Third Normal Form (3NF) ✓
- Already in 2NF
- No transitive dependencies
- All attributes depend only on the primary key

**Example:**
- City information is separated into its own table (Cities) rather than storing city_name in Theatres
- SeatTypes is a separate table, avoiding duplication of type information in Seats
- Movie information is not duplicated in Shows table

---

### Boyce-Codd Normal Form (BCNF) ✓
- Already in 3NF
- For every functional dependency X → Y, X is a superkey

**Example:**
- In Theatres table: theatre_id → city_id (theatre_id is a superkey)
- In Shows table: show_id → (movie_id, screen_id, show_date, show_time) (show_id is a superkey)
- All foreign key relationships maintain BCNF

---

## Sample Data

### Cities (5 records)
| city_id | city_name | state | country |
|---------|-----------|-------|---------|
| 1 | Mumbai | Maharashtra | India |
| 2 | Bangalore | Karnataka | India |
| 3 | Delhi | Delhi | India |
| 4 | Chennai | Tamil Nadu | India |
| 5 | Pune | Maharashtra | India |

---

### Movies (5 records)
| movie_id | title | duration_minutes | language | genre | release_date | rating |
|----------|-------|------------------|----------|-------|--------------|--------|
| 1 | Pathaan | 146 | Hindi | Action/Thriller | 2023-01-25 | UA |
| 2 | RRR | 187 | Telugu | Action/Drama | 2022-03-25 | UA |
| 3 | Jawan | 169 | Hindi | Action/Thriller | 2023-09-07 | UA |
| 4 | Ponniyin Selvan 2 | 164 | Tamil | Historical/Drama | 2023-04-28 | U |
| 5 | The Kerala Story | 138 | Hindi | Drama | 2023-05-05 | A |

---

### Theatres (5 records)
| theatre_id | theatre_name | address | city_id | phone | total_screens |
|------------|--------------|---------|---------|-------|---------------|
| 1 | PVR Phoenix Mills | High Street Phoenix, Lower Parel | 1 | 022-66529999 | 8 |
| 2 | INOX Garuda Mall | Magrath Road, Bangalore | 2 | 080-41512345 | 6 |
| 3 | Cinepolis DLF Place | Saket, New Delhi | 3 | 011-40525252 | 5 |
| 4 | PVR IMAX Forum Mall | Koramangala, Bangalore | 2 | 080-67829999 | 4 |
| 5 | PVR Phoenix Market City | Viman Nagar, Pune | 5 | 020-67129999 | 7 |

---

### Screens (10 records)
| screen_id | screen_name | theatre_id | total_seats | screen_type |
|-----------|-------------|------------|-------------|-------------|
| 1 | Screen 1 | 1 | 200 | Regular |
| 2 | Screen 2 | 1 | 180 | Regular |
| 3 | Screen 3 | 1 | 250 | IMAX |
| 4 | Screen 1 | 2 | 150 | Regular |
| 5 | Screen 2 | 2 | 170 | 3D |
| 6 | Screen 1 | 3 | 160 | Regular |
| 7 | Screen 2 | 3 | 200 | 4DX |
| 8 | Screen 1 | 4 | 300 | IMAX |
| 9 | Screen 1 | 5 | 190 | Regular |
| 10 | Screen 2 | 5 | 220 | 3D |

---

### SeatTypes (4 records)
| seat_type_id | type_name | price_multiplier | description |
|--------------|-----------|------------------|-------------|
| 1 | Regular | 1.00 | Standard seating |
| 2 | Premium | 1.50 | Premium seating with extra legroom |
| 3 | Recliner | 2.00 | Luxury recliner seats |
| 4 | Couple | 1.75 | Couple seats |

---

### Shows (Sample - 12 records shown)
| show_id | movie_id | screen_id | show_date | show_time | price | available_seats | show_type |
|---------|----------|-----------|-----------|-----------|-------|-----------------|-----------|
| 1 | 1 | 1 | 2026-01-29 | 10:00:00 | 250.00 | 200 | Regular |
| 2 | 1 | 1 | 2026-01-29 | 13:30:00 | 300.00 | 200 | Regular |
| 3 | 1 | 1 | 2026-01-29 | 17:00:00 | 350.00 | 200 | Regular |
| 4 | 1 | 1 | 2026-01-29 | 20:30:00 | 400.00 | 200 | Regular |
| 13 | 2 | 2 | 2026-01-29 | 11:00:00 | 280.00 | 180 | Regular |
| 14 | 2 | 2 | 2026-01-29 | 15:00:00 | 320.00 | 180 | Regular |
| 15 | 2 | 2 | 2026-01-29 | 19:00:00 | 380.00 | 180 | Regular |
| 19 | 3 | 3 | 2026-01-29 | 12:00:00 | 450.00 | 250 | IMAX |
| 20 | 3 | 3 | 2026-01-29 | 16:00:00 | 500.00 | 250 | IMAX |
| 21 | 3 | 3 | 2026-01-29 | 20:00:00 | 550.00 | 250 | IMAX |

---

### Bookings (8 records)
| booking_id | show_id | seat_id | customer_name | customer_email | customer_phone | status | total_price |
|------------|---------|---------|---------------|----------------|----------------|---------|-------------|
| 1 | 1 | 1 | Rahul Sharma | rahul.sharma@email.com | 9876543210 | CONFIRMED | 250.00 |
| 2 | 1 | 2 | Priya Gupta | priya.gupta@email.com | 9876543211 | CONFIRMED | 250.00 |
| 3 | 1 | 3 | Amit Patel | amit.patel@email.com | 9876543212 | CONFIRMED | 250.00 |
| 4 | 2 | 4 | Sneha Reddy | sneha.reddy@email.com | 9876543213 | CONFIRMED | 300.00 |
| 5 | 2 | 5 | Vikram Singh | vikram.singh@email.com | 9876543214 | CONFIRMED | 300.00 |
| 6 | 3 | 6 | Anjali Mehta | anjali.mehta@email.com | 9876543215 | CONFIRMED | 350.00 |
| 7 | 4 | 7 | Karan Verma | karan.verma@email.com | 9876543216 | CANCELLED | 400.00 |
| 8 | 5 | 8 | Neha Jain | neha.jain@email.com | 9876543217 | CONFIRMED | 250.00 |

---

## Query Solutions

### P1: Create Tables with Sample Data

See [schema.sql](schema.sql) for complete SQL script containing:
- Table creation statements
- Sample data insertion
- Data verification queries

**Key Features:**
- Proper foreign key relationships
- Appropriate indexes for performance
- Cascading deletes where appropriate
- Constraints to maintain data integrity

---

### P2: List All Shows on a Given Date at a Given Theatre

**Main Query:**
```sql
SELECT 
    t.theatre_name,
    t.address,
    c.city_name,
    m.title AS movie_name,
    m.language,
    m.duration_minutes,
    m.rating,
    sc.screen_name,
    sc.screen_type,
    s.show_date,
    s.show_time,
    s.show_type,
    s.price AS base_price,
    s.available_seats,
    sc.total_seats
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
INNER JOIN Cities c ON t.city_id = c.city_id
WHERE t.theatre_id = 1  -- Replace with actual theatre_id
  AND s.show_date = '2026-01-29'  -- Replace with actual date
ORDER BY s.show_time;
```

**Sample Output for Theatre ID 1, Date 2026-01-29:**
| theatre_name | movie_name | screen_name | show_date | show_time | price | available_seats |
|--------------|------------|-------------|-----------|-----------|-------|-----------------|
| PVR Phoenix Mills | Pathaan | Screen 1 | 2026-01-29 | 10:00:00 | 250.00 | 200 |
| PVR Phoenix Mills | Pathaan | Screen 1 | 2026-01-29 | 13:30:00 | 300.00 | 200 |
| PVR Phoenix Mills | RRR | Screen 2 | 2026-01-29 | 11:00:00 | 280.00 | 180 |
| PVR Phoenix Mills | Jawan | Screen 3 | 2026-01-29 | 12:00:00 | 450.00 | 250 |
| PVR Phoenix Mills | Jawan | Screen 3 | 2026-01-29 | 16:00:00 | 500.00 | 250 |

See [queries.sql](queries.sql) for:
- Multiple variations of the P2 query
- Additional useful queries
- Formatted output examples

---

## How to Use

### Setup Instructions

1. **Import the schema:**
   ```bash
   mysql -u username -p database_name < schema.sql
   ```

2. **Run queries:**
   ```bash
   mysql -u username -p database_name < queries.sql
   ```

### Testing

All SQL queries are tested and executable directly on MySQL database. The schema includes:
- Sample data for testing
- Proper indexes for performance
- Foreign key constraints for data integrity
- Comments for documentation

---

## Files Included

1. **schema.sql** - Complete database schema with table creation and sample data
2. **queries.sql** - Query solutions for P2 and additional helpful queries
3. **README.md** - This documentation file

---

## Database Characteristics

✓ **Normalized:** Follows 1NF, 2NF, 3NF, and BCNF
✓ **Scalable:** Designed to handle multiple theatres, screens, and shows
✓ **Performant:** Appropriate indexes on frequently queried columns
✓ **Maintainable:** Clear naming conventions and proper documentation
✓ **Data Integrity:** Foreign key constraints and cascading rules
✓ **Flexible:** Supports different seat types, screen types, and pricing models

---

## Future Enhancements

Potential additions to consider:
- User/Customer table for registered users
- Payment transactions table
- Reviews and ratings table
- Loyalty programs/offers table
- Food & beverage bookings
- Movie cast and crew information
- Theatre amenities details

---

**Author:** Database Design Assignment for Airtribe
**Date:** January 29, 2026
**Database:** MySQL Compatible
