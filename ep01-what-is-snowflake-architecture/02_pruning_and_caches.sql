/* =====================================================================
   Snowflake Fundamentals #01 · 02_pruning_and_caches.sql 
   Micro-partitions, pruning, and the three caches.
   Starting here? Run 00_setup.sql first.
   Run one statement at a time. If SUSPEND says the warehouse is already
   suspended, that's fine: carry on.
   ===================================================================== */

USE ROLE SYSADMIN;
USE WAREHOUSE FUND_WH;
USE SCHEMA SF_FUNDAMENTALS.EP01;

-- For the pruning part, every run must really execute
ALTER SESSION SET USE_CACHED_RESULT = FALSE;

/* ----------  · Micro-partitions and pruning ------------------------ */

-- 1. How many micro-partitions, and how well sorted by date?
SELECT SYSTEM$CLUSTERING_INFORMATION('BOOKINGS', '(booking_date)');
SELECT SYSTEM$CLUSTERING_INFORMATION('BOOKINGS_SHUFFLED', '(booking_date)');
--   Look at: total_partition_count, average_depth (near 1 = well clustered)

-- 2. Plan only: EXPLAIN shows partitionsTotal vs partitionsAssigned, nothing runs
EXPLAIN
SELECT fare_class, COUNT(*) AS bookings
FROM BOOKINGS
WHERE booking_date = '2026-03-15'
GROUP BY fare_class;

-- 3. Same query, date-ordered table: few partitions scanned
SELECT fare_class, COUNT(*) AS bookings, SUM(fare_amount) AS revenue
FROM BOOKINGS
WHERE booking_date = '2026-03-15'
GROUP BY fare_class;

-- 4. Same query, shuffled table: almost every partition scanned
SELECT fare_class, COUNT(*) AS bookings, SUM(fare_amount) AS revenue
FROM BOOKINGS_SHUFFLED
WHERE booking_date = '2026-03-15'
GROUP BY fare_class;
--   Query Profile > TableScan: "Partitions scanned" vs "Partitions total"

/* ---------- W12 · The three caches ------------------------------------- */

ALTER SESSION SET USE_CACHED_RESULT = TRUE;   -- the default

-- 5. Cold run: warehouse starts, reads from remote storage
ALTER WAREHOUSE FUND_WH SUSPEND;
SELECT booking_channel, fare_class, COUNT(*) AS bookings, AVG(fare_amount) AS avg_fare
FROM BOOKINGS
WHERE booking_date >= '2026-01-01'
GROUP BY booking_channel, fare_class;

-- 6. Exact same text: RESULT CACHE (profile shows QUERY RESULT REUSE, no warehouse)
SELECT booking_channel, fare_class, COUNT(*) AS bookings, AVG(fare_amount) AS avg_fare
FROM BOOKINGS
WHERE booking_date >= '2026-01-01'
GROUP BY booking_channel, fare_class;

-- 7. One alias changed: result cache misses, WAREHOUSE CACHE helps
--    (profile: "Percentage scanned from cache")
SELECT booking_channel, fare_class, COUNT(*) AS bookings, AVG(fare_amount) AS average_fare
FROM BOOKINGS
WHERE booking_date >= '2026-01-01'
GROUP BY booking_channel, fare_class;

-- 8. Suspend: the warehouse cache is gone, the result cache is not
ALTER WAREHOUSE FUND_WH SUSPEND;
SELECT booking_channel, fare_class, COUNT(*) AS bookings, AVG(fare_amount) AS avg_fare
FROM BOOKINGS
WHERE booking_date >= '2026-01-01'
GROUP BY booking_channel, fare_class;        -- still answered by the result cache

-- 9. METADATA: answered with the warehouse switched off
ALTER WAREHOUSE FUND_WH SUSPEND;
SELECT COUNT(*) FROM BOOKINGS;               -- profile: METADATA-BASED RESULT
SELECT MIN(booking_date), MAX(booking_date) FROM BOOKINGS;
SHOW WAREHOUSES LIKE 'FUND_WH';              -- still SUSPENDED

-- 10. The trap: benchmarking with the result cache on.
--     Turn it off in your session before you compare sizes or rewrites.
ALTER SESSION SET USE_CACHED_RESULT = FALSE;
SHOW PARAMETERS LIKE 'USE_CACHED_RESULT' IN SESSION;
