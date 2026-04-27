create database Ola;
use Ola;
select * from bookings;

# 1. Total Revenue generated

select sum(booking_value) as total_revenue
from bookings
where booking_status = 'Success';

# 2. Ride status Distribution

select booking_status, count(*) as total_rides 
from bookings
group by booking_status;

# 3. Revenue by vehicle type
select vehicle_type, sum(booking_value) as revenue
from bookings
where booking_status = 'Success'
group by vehicle_type 
order by revenue DESC;

# 4. Peak Hours Analysis

select 
extract(hour from time) as hour,
count(*) as total_rides
from bookings
group by hour
order by total_rides DESC;

# 5. Top locations(demand analysis)

select pickup_location,
count(*) as rides 
from bookings
group by pickup_location
order by rides DESC
limit 10;

# 6. Route Analysis

SELECT 
    pickup_location,
    drop_location,
    COUNT(*) AS total_rides,
    SUM(booking_value) AS revenue
FROM bookings
WHERE booking_status = 'Success'
GROUP BY pickup_location, drop_location
ORDER BY revenue DESC
limit 10;

# 7. Payment Behaviour

SELECT 
    payment_method,
    COUNT(*) AS rides,
    SUM(booking_value) AS revenue
FROM bookings
GROUP BY payment_method;

# 8. Average Rating Analysis

SELECT 
    vehicle_type,
    AVG(driver_ratings) AS avg_driver_rating,
    AVG(customer_rating) AS avg_customer_rating
FROM bookings
GROUP BY vehicle_type;

# 9. Revenue per Kilometre

SELECT 
    vehicle_type,
    SUM(booking_value) / SUM(ride_distance) AS revenue_per_km
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type;

# 10. ranking vehicle types

SELECT 
    vehicle_type,
    SUM(booking_value) AS revenue,
    RANK() OVER (ORDER BY SUM(booking_value) DESC) AS rnk
FROM bookings
WHERE booking_status = 'Success'
GROUP BY vehicle_type;

# 11. Running Revenue Trend

SELECT 
    date,
    SUM(booking_value) AS daily_revenue,
    SUM(SUM(booking_value)) OVER (ORDER BY date) AS cumulative_revenue
FROM bookings
WHERE booking_status = 'Success'
GROUP BY date;

# 12. revenue percentage contribution by vehicle type

WITH revenue_cte AS (
    SELECT 
        vehicle_type,
        SUM(booking_value) AS revenue
    FROM bookings
    WHERE booking_status = 'Success'
    GROUP BY vehicle_type
)
SELECT *,
       revenue / SUM(revenue) OVER () * 100 AS percentage_contribution
FROM revenue_cte;

# 13. Identify High value rides

SELECT *
FROM bookings
WHERE booking_value > (
    SELECT AVG(booking_value)
    FROM bookings
);

# 14. Busiest Day

SELECT 
    date,
    COUNT(*) AS rides
FROM bookings
GROUP BY date
ORDER BY rides DESC
LIMIT 1;

# 15. Customer Segmentaion

SELECT 
    booking_id,
    SUM(booking_value) AS total_spent,
    CASE 
        WHEN SUM(booking_value) > 1000 THEN 'High Value'
        WHEN SUM(booking_value) BETWEEN 500 AND 1000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY booking_id;

# 16. Monthly Retention Style

SELECT 
    DATE_FORMAT(date, '%m-%d') AS month,
    COUNT(*) AS total_rides,
    SUM(booking_value) AS revenue
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY month
ORDER BY month;

# 17. Count of Repeated route

SELECT 
    pickup_location,
    drop_location,
    COUNT(*) AS repeat_routes
FROM bookings
GROUP BY pickup_location, drop_location
HAVING COUNT(*) > 10
ORDER BY repeat_routes DESC;

# 18. Top 3 Routes per Vehicle Type

SELECT *
FROM (
    SELECT 
        vehicle_type,
        pickup_location,
        drop_location,
        SUM(booking_value) AS revenue,
        RANK() OVER (
            PARTITION BY vehicle_type 
            ORDER BY SUM(booking_value) DESC
        ) AS rank_position
    FROM bookings
    WHERE Booking_Status = 'Success'
    GROUP BY vehicle_type, pickup_location, drop_location
) ranked
WHERE rank_position <= 3;

# 19. Cancellation Impact on Revenue

SELECT 
    vehicle_type,

    SUM(CASE 
            WHEN Booking_Status LIKE 'Canceled%' 
            THEN booking_value 
            ELSE 0 
        END) AS lost_revenue,

    SUM(CASE 
            WHEN Booking_Status = 'Success' 
            THEN booking_value 
            ELSE 0 
        END) AS actual_revenue,

    ROUND(
        SUM(CASE 
                WHEN Booking_Status LIKE 'Canceled%' 
                THEN booking_value 
                ELSE 0 
            END) * 100.0 
        / SUM(booking_value), 2
    ) AS loss_percentage

FROM bookings
GROUP BY vehicle_type
ORDER BY loss_percentage DESC;

# 20. Ride Distance Bucketing

SELECT 
    CASE 
        WHEN ride_distance < 5 THEN 'Short Ride'
        WHEN ride_distance BETWEEN 5 AND 15 THEN 'Medium Ride'
        ELSE 'Long Ride'
    END AS ride_category,
    COUNT(*) AS total_rides,
    SUM(booking_value) AS revenue
FROM bookings
GROUP BY ride_category;