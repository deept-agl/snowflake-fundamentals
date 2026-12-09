/* =====================================================================
   Snowflake Fundamentals #01 · What Is Snowflake + Architecture
   00_setup.sql : run this once, before the other scripts
   ---------------------------------------------------------------------
   Creates:  warehouse FUND_WH (X-Small), database SF_FUNDAMENTALS,
             schema EP01, two 20-million-row tables with the same rows:
               BOOKINGS           loaded in date order  (good pruning)
               BOOKINGS_SHUFFLED  loaded in random order (poor pruning)
   Runs on a plain Snowflake free trial. No AI features, no external access.
   Re-running is safe: every statement uses IF NOT EXISTS.
   Takes a few minutes on an X-Small warehouse.
   ===================================================================== */

-- Least privilege: SYSADMIN owns databases and warehouses, not ACCOUNTADMIN.
USE ROLE SYSADMIN;

-- 1. Compute ----------------------------------------------------------
CREATE WAREHOUSE IF NOT EXISTS FUND_WH
  WAREHOUSE_SIZE      = 'XSMALL'
  AUTO_SUSPEND        = 60          -- seconds idle before it switches off
  AUTO_RESUME         = TRUE        -- wakes up when a query arrives
  INITIALLY_SUSPENDED = TRUE        -- no credits until first use
  COMMENT = 'Snowflake Fundamentals demo warehouse';

USE WAREHOUSE FUND_WH;

-- 2. Database and schema --------------------------------------------
CREATE DATABASE IF NOT EXISTS SF_FUNDAMENTALS
  COMMENT = 'Snowflake Fundamentals demo data';
CREATE SCHEMA IF NOT EXISTS SF_FUNDAMENTALS.EP01
  COMMENT = 'Architecture demos: micro-partitions, pruning, caches';

USE SCHEMA SF_FUNDAMENTALS.EP01;

-- 3. BOOKINGS: 20 million fictional bookings, inserted in date order --
--    Two years of dates, so every micro-partition holds a narrow date range.
CREATE TABLE IF NOT EXISTS BOOKINGS AS
WITH g AS (
  SELECT SEQ8() AS n
  FROM TABLE(GENERATOR(ROWCOUNT => 20000000))
)
SELECT
  n                                                        AS booking_id,
  DATEADD('day', FLOOR(n / 27400)::INT, '2025-01-01'::DATE) AS booking_date,   -- ~730 days
  UNIFORM(1, 500000, RANDOM())                             AS passenger_id,
  ARRAY_CONSTRUCT('DEL','BOM','BLR','DXB','SIN','LHR','AMS','JFK')[UNIFORM(0, 7, RANDOM())]::STRING
                                                           AS destination_code,
  ARRAY_CONSTRUCT('ECONOMY','PREMIUM','BUSINESS')[UNIFORM(0, 2, RANDOM())]::STRING
                                                           AS fare_class,
  ARRAY_CONSTRUCT('WEB','APP','AGENT')[UNIFORM(0, 2, RANDOM())]::STRING
                                                           AS booking_channel,
  ROUND(UNIFORM(2500, 90000, RANDOM()) / 1.0, 2)           AS fare_amount,
  CURRENT_TIMESTAMP()                                      AS _loaded_at       -- lineage column
FROM g
ORDER BY booking_date;

-- 4. Same rows, random order: dates are spread over every micro-partition
CREATE TABLE IF NOT EXISTS BOOKINGS_SHUFFLED AS
SELECT * FROM BOOKINGS
ORDER BY RANDOM();

-- 5. Check
SELECT COUNT(*) AS rows_loaded, MIN(booking_date) AS first_day, MAX(booking_date) AS last_day
FROM BOOKINGS;

ALTER WAREHOUSE FUND_WH SUSPEND;   -- stop billing until you need it
