-- ============================================================================
-- BookMyShow - Query Solutions
-- ============================================================================

-- ============================================================================
-- P2: Query to list all shows on a given date at a given theatre 
--     along with their respective show timings
-- ============================================================================

-- Solution using Theatre ID and Date as parameters
-- Replace @theatre_id and @show_date with actual values

-- Example 1: Using variable placeholders (for parameterized queries)
-- SET @theatre_id = 1;
-- SET @show_date = '2026-01-29';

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

-- ============================================================================
-- Alternative Query: Using Theatre Name and Date (more user-friendly)
-- ============================================================================

SELECT 
    t.theatre_name,
    t.address,
    c.city_name,
    m.title AS movie_name,
    m.language,
    m.genre,
    m.duration_minutes,
    m.rating,
    sc.screen_name,
    sc.screen_type,
    s.show_date,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time_formatted,
    s.show_type,
    CONCAT('₹', FORMAT(s.price, 2)) AS price,
    s.available_seats,
    sc.total_seats,
    CONCAT(ROUND((sc.total_seats - s.available_seats) * 100.0 / sc.total_seats, 1), '%') AS occupancy_rate
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
INNER JOIN Cities c ON t.city_id = c.city_id
WHERE t.theatre_name = 'PVR Phoenix Mills'  -- Replace with actual theatre name
  AND s.show_date = '2026-01-29'  -- Replace with actual date
ORDER BY s.show_time;

-- ============================================================================
-- Enhanced Query: Grouped by Movie (as shown in BookMyShow UI)
-- ============================================================================

SELECT 
    m.title AS movie_name,
    m.language,
    m.genre,
    m.rating,
    CONCAT(m.duration_minutes, ' mins') AS duration,
    sc.screen_name,
    sc.screen_type,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time,
    s.show_type,
    CONCAT('₹', s.price) AS price,
    CASE 
        WHEN s.available_seats = 0 THEN 'SOLD OUT'
        WHEN s.available_seats < 20 THEN 'FAST FILLING'
        ELSE 'AVAILABLE'
    END AS availability_status,
    s.available_seats
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
WHERE t.theatre_id = 1
  AND s.show_date = '2026-01-29'
ORDER BY m.title, s.show_time;

-- ============================================================================
-- Additional Useful Queries
-- ============================================================================

-- Query 1: Get all shows for the next 7 days at a specific theatre
SELECT 
    s.show_date,
    DAYNAME(s.show_date) AS day_name,
    m.title AS movie_name,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time,
    sc.screen_name,
    s.price,
    s.available_seats
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
WHERE t.theatre_id = 1
  AND s.show_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)
ORDER BY s.show_date, s.show_time;

-- Query 2: Get all theatres showing a specific movie on a given date
SELECT 
    t.theatre_name,
    t.address,
    c.city_name,
    sc.screen_name,
    sc.screen_type,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time,
    s.price,
    s.available_seats
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Cities c ON t.city_id = c.city_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
WHERE m.title = 'Pathaan'
  AND s.show_date = '2026-01-29'
  AND c.city_name = 'Mumbai'
ORDER BY t.theatre_name, s.show_time;

-- Query 3: Get available seats breakdown by seat type for a show
SELECT 
    st.type_name,
    st.price_multiplier,
    COUNT(se.seat_id) AS total_seats,
    COUNT(se.seat_id) - COUNT(b.booking_id) AS available_seats,
    ROUND(s.price * st.price_multiplier, 2) AS actual_price
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Seats se ON sc.screen_id = se.screen_id
INNER JOIN SeatTypes st ON se.seat_type_id = st.seat_type_id
LEFT JOIN Bookings b ON s.show_id = b.show_id AND se.seat_id = b.seat_id AND b.status = 'CONFIRMED'
WHERE s.show_id = 1
GROUP BY st.type_name, st.price_multiplier, s.price
ORDER BY st.price_multiplier;

-- Query 4: Get booking statistics for a theatre on a specific date
SELECT 
    t.theatre_name,
    s.show_date,
    COUNT(DISTINCT s.show_id) AS total_shows,
    SUM(sc.total_seats) AS total_capacity,
    SUM(sc.total_seats - s.available_seats) AS total_booked,
    SUM(s.available_seats) AS total_available,
    ROUND(SUM(sc.total_seats - s.available_seats) * 100.0 / SUM(sc.total_seats), 2) AS occupancy_percentage,
    SUM(b.total_price) AS total_revenue
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
LEFT JOIN Bookings b ON s.show_id = b.show_id AND b.status = 'CONFIRMED'
WHERE t.theatre_id = 1
  AND s.show_date = '2026-01-29'
GROUP BY t.theatre_name, s.show_date;

-- Query 5: Get most popular movies by bookings
SELECT 
    m.title,
    m.language,
    m.genre,
    COUNT(b.booking_id) AS total_bookings,
    SUM(b.total_price) AS total_revenue,
    AVG(b.total_price) AS avg_ticket_price
FROM Movies m
INNER JOIN Shows s ON m.movie_id = s.movie_id
INNER JOIN Bookings b ON s.show_id = b.show_id
WHERE b.status = 'CONFIRMED'
  AND s.show_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
GROUP BY m.movie_id, m.title, m.language, m.genre
ORDER BY total_bookings DESC
LIMIT 10;

-- ============================================================================
-- Test Data Verification
-- ============================================================================

-- Verify the P2 query with sample data
SELECT 'P2 Query Results for Theatre: PVR Phoenix Mills, Date: 2026-01-29' AS query_description;

SELECT 
    t.theatre_name,
    m.title AS movie_name,
    sc.screen_name,
    s.show_date,
    TIME_FORMAT(s.show_time, '%h:%i %p') AS show_time,
    s.price,
    s.available_seats
FROM Shows s
INNER JOIN Screens sc ON s.screen_id = sc.screen_id
INNER JOIN Theatres t ON sc.theatre_id = t.theatre_id
INNER JOIN Movies m ON s.movie_id = m.movie_id
WHERE t.theatre_id = 1
  AND s.show_date = '2026-01-29'
ORDER BY s.show_time;
