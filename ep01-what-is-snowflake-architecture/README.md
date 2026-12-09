# Episode 01: What Is Snowflake + Architecture

20 million rows of fictional booking data, loaded twice (once in date order, once shuffled), so you can see micro-partitions, pruning and the three caches for yourself.

## Run order
| File | What it does |
|---|---|
| `00_setup.sql` | X-Small warehouse, database `SF_FUNDAMENTALS`, schema `EP01`, two 20M-row tables. Run once (a few minutes). |
| `01_warehouses.sql` | Create, inspect, resize, suspend and resume a warehouse; parameters and grants |
| `02_pruning_and_caches.sql` | Micro-partitions and pruning, then the result cache, warehouse cache and metadata |
| `03_query_profile.sql` | A query with a filter, join, aggregate and sort, plus its operator stats as rows |
| `99_cleanup.sql` | Drops this episode's objects (keeps the database and warehouse for episode 02) |

## Watch out
- Comparing warehouse sizes or query rewrites? Switch the result cache off first: `ALTER SESSION SET USE_CACHED_RESULT = FALSE;`
- Block 8 in `01_warehouses.sql` is reference syntax. Multi-cluster and query acceleration need Enterprise edition, and extra warehouses or compute pools cost credits.

## Cost
The whole episode stays well inside free-trial credits on X-Small, with auto-suspend at 60 seconds.
