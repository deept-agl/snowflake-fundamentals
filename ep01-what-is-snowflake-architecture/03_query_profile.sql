/* =====================================================================
   Snowflake Fundamentals #01 · 03_query_profile.sql  
   A first look at the Query Profile.
   Starting here? Run 00_setup.sql first.
   ===================================================================== */

USE ROLE SYSADMIN;
USE WAREHOUSE FUND_WH;
USE SCHEMA SF_FUNDAMENTALS.EP01;
ALTER SESSION SET USE_CACHED_RESULT = FALSE;   -- we want a real run to look at

-- Tag the work so it's easy to find in Query History
ALTER SESSION SET QUERY_TAG = 'fundamentals_ep01_profile';

-- 1. A query with a filter, a join, an aggregate and a sort
WITH daily AS (
  SELECT booking_date, destination_code, COUNT(*) AS bookings, SUM(fare_amount) AS revenue
  FROM BOOKINGS
  WHERE booking_date BETWEEN '2026-01-01' AND '2026-03-31'
  GROUP BY booking_date, destination_code
),
targets AS (
  SELECT column1 AS destination_code, column2 AS region
  FROM VALUES ('DEL','India'),('BOM','India'),('BLR','India'),
              ('DXB','Middle East'),('SIN','Asia'),
              ('LHR','Europe'),('AMS','Europe'),('JFK','Americas')
)
SELECT t.region, d.booking_date, SUM(d.bookings) AS bookings, SUM(d.revenue) AS revenue
FROM daily d
JOIN targets t ON t.destination_code = d.destination_code
GROUP BY t.region, d.booking_date
ORDER BY t.region, d.booking_date;

-- 2. The same numbers as rows, operator by operator
SELECT operator_id, operator_type,
       operator_statistics:output_rows::NUMBER          AS output_rows,
       execution_time_breakdown:overall_percentage::FLOAT AS pct_of_time
FROM TABLE(GET_QUERY_OPERATOR_STATS(LAST_QUERY_ID(-1)))
ORDER BY operator_id;
-- LAST_QUERY_ID(-1) = the query before this one. If you ran something in between,
-- paste the query ID from Query History instead.

ALTER SESSION UNSET QUERY_TAG;
