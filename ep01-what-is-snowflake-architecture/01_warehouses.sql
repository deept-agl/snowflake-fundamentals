/* =====================================================================
   Snowflake Fundamentals #01 · 01_warehouses.sql  
   Create, inspect, resize, suspend and resume a virtual warehouse.
   Starting here? Run 00_setup.sql first.
   Run one statement at a time (Ctrl/Cmd + Enter).
   ===================================================================== */

USE ROLE SYSADMIN;

-- 1. Create a warehouse with every everyday setting written out --------

CREATE WAREHOUSE IF NOT EXISTS EP01_DEMO_WH
  WAREHOUSE_SIZE      = 'XSMALL'      -- XSMALL ... 6X-LARGE (Gen2: up to 4X-LARGE)
  WAREHOUSE_TYPE      = 'STANDARD'    -- or 'SNOWPARK-OPTIMIZED/ADAPTIVE/INTERACTIVE'
  AUTO_SUSPEND        = 60            -- seconds; SQL default is 600
  AUTO_RESUME         = TRUE          -- default TRUE
  INITIALLY_SUSPENDED = TRUE          -- default FALSE: would start billing now
  COMMENT             = 'Fundamentals #01 demo warehouse';

-- 2. Look at it: state, size, type, generation, clusters, auto_suspend, owner
SHOW WAREHOUSES LIKE 'EP01_DEMO_WH';

-- Every parameter with its default and where it was set
SHOW PARAMETERS IN WAREHOUSE EP01_DEMO_WH;
--   MAX_CONCURRENCY_LEVEL                8
--   STATEMENT_QUEUED_TIMEOUT_IN_SECONDS  0       (no limit)
--   STATEMENT_TIMEOUT_IN_SECONDS         172800  (two days)

-- 3. Use it: auto-resume wakes it up -------------------------------------
USE WAREHOUSE EP01_DEMO_WH;
SELECT COUNT(DISTINCT passenger_id) AS passengers
FROM SF_FUNDAMENTALS.EP01.BOOKINGS;
SHOW WAREHOUSES LIKE 'EP01_DEMO_WH';            -- state = STARTED

-- 4. Resize while it runs (running queries finish on the old size) -------
ALTER WAREHOUSE EP01_DEMO_WH SET WAREHOUSE_SIZE = 'SMALL';
ALTER WAREHOUSE EP01_DEMO_WH SET WAREHOUSE_SIZE = 'XSMALL';   -- back down

-- 5. Change behaviour -----------------------------------------------------
ALTER WAREHOUSE EP01_DEMO_WH SET AUTO_SUSPEND = 300;          -- e.g. a BI warehouse keeps its cache longer
ALTER WAREHOUSE EP01_DEMO_WH SET STATEMENT_TIMEOUT_IN_SECONDS = 3600;  -- one-hour safety net

-- 6. States and commands ----------------------------------------------------
ALTER WAREHOUSE EP01_DEMO_WH SUSPEND;              -- lets running queries finish first
ALTER WAREHOUSE EP01_DEMO_WH RESUME IF SUSPENDED;  -- no error if it's already running
ALTER WAREHOUSE EP01_DEMO_WH ABORT ALL QUERIES;    -- cancels running + queued, stays STARTED
ALTER WAREHOUSE EP01_DEMO_WH SUSPEND;
SHOW WAREHOUSES LIKE 'EP01_DEMO_WH';               -- state = SUSPENDED

-- 7. Who may do what: USAGE, OPERATE, MODIFY, MONITOR, OWNERSHIP
SHOW GRANTS ON WAREHOUSE EP01_DEMO_WH;

/* 8. Reference syntax:  (extra warehouses and pools cost credits) ---

-- Multi-cluster (Enterprise edition and above): scale OUT for queues
ALTER WAREHOUSE EP01_DEMO_WH SET
  MIN_CLUSTER_COUNT = 1
  MAX_CLUSTER_COUNT = 3
  SCALING_POLICY    = 'STANDARD';      -- or 'ECONOMY'

-- Generation 2 standard warehouse
CREATE WAREHOUSE IF NOT EXISTS GEN2_WH
  WAREHOUSE_SIZE = 'XSMALL'
  GENERATION     = '2';

-- Snowpark-optimized: more memory per node for ML / Python
CREATE WAREHOUSE IF NOT EXISTS ML_WH
  WAREHOUSE_SIZE      = 'MEDIUM'
  WAREHOUSE_TYPE      = 'SNOWPARK-OPTIMIZED'
  RESOURCE_CONSTRAINT = 'MEMORY_16X';

-- Query Acceleration Service (Enterprise)
ALTER WAREHOUSE EP01_DEMO_WH SET
  ENABLE_QUERY_ACCELERATION           = TRUE
  QUERY_ACCELERATION_MAX_SCALE_FACTOR = 8;

-- Compute pool (Snowpark Container Services, notebooks on container runtime)
CREATE COMPUTE POOL IF NOT EXISTS EP01_POOL
  MIN_NODES         = 1
  MAX_NODES         = 1
  INSTANCE_FAMILY   = CPU_X64_XS
  AUTO_RESUME       = TRUE
  AUTO_SUSPEND_SECS = 300
  INITIALLY_SUSPENDED = TRUE;
SHOW COMPUTE POOLS;
------------------------------------------------------------------------- */
