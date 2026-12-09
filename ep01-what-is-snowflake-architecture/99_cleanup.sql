/* =====================================================================
   Snowflake Fundamentals #01 · 99_cleanup.sql
   Removes ONLY the objects this episode created.
   Keep SF_FUNDAMENTALS and FUND_WH if you are going on to the next
   episode: later episodes add their own schemas to the same database.
   ===================================================================== */

USE ROLE SYSADMIN;

-- Demo warehouse created in 01_warehouses.sql
DROP WAREHOUSE IF EXISTS EP01_DEMO_WH;

-- Only if you created them from the syntax-only block in 01_warehouses.sql
DROP WAREHOUSE IF EXISTS GEN2_WH;
DROP WAREHOUSE IF EXISTS ML_WH;
-- DROP COMPUTE POOL IF EXISTS EP01_POOL;   -- needs the pool's owner role

-- This episode's schema (both 20M-row tables)
DROP SCHEMA IF EXISTS SF_FUNDAMENTALS.EP01;

-- Everything, only when you are completely done with the series:
-- DROP DATABASE IF EXISTS SF_FUNDAMENTALS;
-- DROP WAREHOUSE IF EXISTS FUND_WH;

ALTER SESSION SET USE_CACHED_RESULT = TRUE;
