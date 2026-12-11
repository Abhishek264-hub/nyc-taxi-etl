-- database: ../nyc.db
---
SELECT source_file, COUNT(*) AS ROW_COUNT
FROM trips
GROUP BY source_file
ORDER BY source_file;


SELECT count(*) AS total_trips,
ROUND(SUM(fare_amount),2) AS total_fare_revenue,
ROUND(AVG(fare_amount),2) AS avg_fare,
ROUND(AVG(trip_distance_km),2) AS avg_distance_km,
ROUND(AVG(trip_duration_minutes),2) AS avg_duration_min
FROM trips;

SELECT
    COUNT(*)                             AS total_trips,
    ROUND(SUM(fare_amount), 2)           AS total_fare_revenue,
    ROUND(AVG(fare_amount), 2)           AS avg_fare,
    ROUND(AVG(trip_distance_km), 2)      AS avg_distance_km,
    ROUND(AVG(trip_duration_minutes), 1) AS avg_duration_min
FROM trips;



SELECT substr (pickup_date, 1,7) AS month,
count(*) AS trips,
round(SUM(fare_amount), 2) AS revenue
FROM trips
GROUP BY substr(pickup_date, 1,7);


WITH monthly AS (
    SELECT SUBSTR(pickup_date, 1, 7) AS month,
           COUNT(*)                  AS trips,
           ROUND(SUM(fare_amount), 2) AS revenue
    FROM trips
    GROUP BY SUBSTR(pickup_date, 1, 7)
)
SELECT month, trips,
       LAG(trips) OVER (ORDER BY month) AS prev_trips
FROM monthly;

SELECT name 
FROM sqlite_master
WHERE type = 'table';


PRAGMA table_info (trips);


WITH monthly AS (
    SELECT SUBSTR(pickup_date, 1, 7) AS month,
           COUNT(*)                  AS trips,
           ROUND(SUM(fare_amount), 2) AS revenue
    FROM trips
    GROUP BY SUBSTR(pickup_date, 1, 7)
)
SELECT month, trips, revenue,
       ROUND(100.0 * (trips - LAG(trips) OVER (ORDER BY month))
             / LAG(trips) OVER (ORDER BY month), 2) AS growth_pct
FROM monthly
ORDER BY month;





WITH monthly as(
    SELECT substr(pickup_date, 1,7) AS month,
    count(*) AS trips,
    round(sum(fare_amount), 2) AS revenue
    FROM trips
    GROUP BY substr(pickup_date, 1,7)
)

SELECT month, trips, revenue,
       ROUND(100.0 * (trips - LAG(trips) OVER (ORDER BY month))
             / LAG (trips) OVER (ORDER BY month),2)
FROM monthly
ORDER BY month;


WITH daily AS(
    SELECT pickup_date, COUNT(*) AS trips
    FROM trips
    GROUP BY pickup_date
)


SELECT pickup_date, trips, 
round(avg(trips) OVER (
ORDER BY pickup_date
ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 0) AS trips_7_day_avg
 FROM daily
 ORDER BY pickup_date;



WITH daily AS (
SELECT pickup_date, count(*) as trips 
FROM trips
GROUP BY pickup_date
)


SELECT pickup_date, trips,
round(avg(trips)OVER (
    ORDER BY pickup_date
    ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 0) AS trips_7_days_avg
    FROM daily
    ORDER BY pickup_date;
    
    
    
SELECT pickup_hour,
       COUNT(*)                   AS trips,
       ROUND(AVG(fare_amount), 2) AS avg_fare,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_trips
FROM trips
GROUP BY pickup_hour
ORDER BY pickup_hour;



SELECT pickup_zone,
       COUNT(*)                   AS trips,
       ROUND(AVG(fare_amount), 2) AS avg_fare,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_trips
FROM trips
GROUP BY pickup_zone
ORDER BY trips DESC
LIMIT 10;




WITH zone_hour AS (
    SELECT pickup_hour, pickup_zone, COUNT(*) AS trips
    FROM trips
    GROUP BY pickup_hour, pickup_zone
),
ranked AS (
    SELECT pickup_hour, pickup_zone, trips,
           RANK() OVER (PARTITION BY pickup_hour ORDER BY trips DESC) AS rnk
    FROM zone_hour
)
SELECT pickup_hour, rnk, pickup_zone, trips
FROM ranked
WHERE rnk <= 3
ORDER BY pickup_hour, rnk;






SELECT
    CASE WHEN STRFTIME('%w', pickup_date) IN ('0', '6')
         THEN 'Weekend' ELSE 'Weekday' END AS day_type,
    CASE WHEN pickup_hour BETWEEN 7 AND 9   THEN 'Morning rush'
         WHEN pickup_hour BETWEEN 16 AND 19 THEN 'Evening rush'
         ELSE 'Off-peak' END                AS period,
    COUNT(*)                                AS trips,
    ROUND(AVG(fare_amount), 2)              AS avg_fare
FROM trips
GROUP BY day_type, period
ORDER BY day_type, trips DESC;



SELECT
    CASE WHEN trip_distance_km < 2  THEN '1: under 2 km'
         WHEN trip_distance_km < 5  THEN '2: 2-5 km'
         WHEN trip_distance_km < 10 THEN '3: 5-10 km'
         WHEN trip_distance_km < 20 THEN '4: 10-20 km'
         ELSE '5: 20+ km' END           AS distance_band,
    COUNT(*)                            AS trips,
    ROUND(AVG(fare_amount), 2)          AS avg_fare,
    ROUND(AVG(trip_duration_minutes), 1) AS avg_duration_min
FROM trips
GROUP BY distance_band
ORDER BY distance_band;




SELECT pickup_hour,
       ROUND(AVG(trip_distance_km / (trip_duration_minutes / 60.0)), 1) AS avg_speed_kmh
FROM trips
WHERE trip_duration_minutes > 0 AND trip_distance_km > 0
GROUP BY pickup_hour
ORDER BY pickup_hour;









WITH zone_month AS (
    SELECT SUBSTR(pickup_date, 1, 7) AS month, pickup_zone, COUNT(*) AS trips
    FROM trips
    GROUP BY 1, 2
),
ranked AS (
    SELECT month, pickup_zone, trips,
           DENSE_RANK() OVER (PARTITION BY month ORDER BY trips DESC) AS rnk
    FROM zone_month
)
SELECT month, rnk, pickup_zone, trips
FROM ranked
WHERE rnk <= 3
ORDER BY month, rnk;




WITH numbered AS (
    SELECT trip_id,
           ROW_NUMBER() OVER (
               PARTITION BY pickup_datetime, dropoff_datetime, pu_location_id,
                            fare_amount, trip_distance_km
               ORDER BY trip_id
           ) AS rn
    FROM trips
)
SELECT COUNT(*) AS duplicate_rows
FROM numbered
WHERE rn > 1;




WITH daily AS (
    SELECT pickup_date, SUM(fare_amount) AS revenue
    FROM trips
    GROUP BY pickup_date
)
SELECT pickup_date,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY pickup_date), 2) AS cumulative_revenue
FROM daily
ORDER BY pickup_date;





SELECT pickup_date, ROUND(revenue, 2) AS revenue
FROM (
    SELECT pickup_date,
           SUM(fare_amount) AS revenue,
           DENSE_RANK() OVER (ORDER BY SUM(fare_amount) DESC) AS rnk
    FROM trips
    GROUP BY pickup_date
)
WHERE rnk = 2;






SELECT pickup_zone, COUNT(*) AS trips
FROM trips
WHERE trip_distance_km >= 1
GROUP BY pickup_zone
HAVING COUNT(*) > 100000
ORDER BY trips DESC;




WITH RECURSIVE calendar(d) AS (
    SELECT MIN(pickup_date) FROM trips
    UNION ALL
    SELECT DATE(d, '+1 day') FROM calendar
    WHERE d < (SELECT MAX(pickup_date) FROM trips)
)
SELECT c.d AS missing_date
FROM calendar c
LEFT JOIN (SELECT DISTINCT pickup_date FROM trips) t ON t.pickup_date = c.d
WHERE t.pickup_date IS NULL;





SELECT pickup_zone,
       SUM(CASE WHEN pickup_date LIKE '2026-01%' THEN 1 ELSE 0 END) AS jan,
       SUM(CASE WHEN pickup_date LIKE '2026-02%' THEN 1 ELSE 0 END) AS feb,
       SUM(CASE WHEN pickup_date LIKE '2026-03%' THEN 1 ELSE 0 END) AS mar
FROM trips
GROUP BY pickup_zone
ORDER BY jan + feb + mar DESC
LIMIT 10;





WITH ordered AS (
    SELECT fare_amount,
           ROW_NUMBER() OVER (ORDER BY fare_amount) AS rn,
           COUNT(*) OVER () AS total
    FROM trips
    WHERE source_file = 'clean_2026-01.parquet'
)
SELECT AVG(fare_amount) AS median_fare
FROM ordered
WHERE rn IN ((total + 1) / 2, (total + 2) / 2);
























