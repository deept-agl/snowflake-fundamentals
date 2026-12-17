# Snowflake Tutorial for Beginners: hands-on SQL for the Snowflake Fundamentals series

**Free, runnable Snowflake SQL for every episode of the DeeptiBuilds Snowflake Fundamentals series: architecture, warehouses, micro-partitions, pruning, caching and Query Profile, and more as episodes go live. Useful for SnowPro Core prep and data engineering interviews.** Runs on a Snowflake free trial with an X-Small warehouse.

[![Watch Episode 01 on YouTube](https://img.youtube.com/vi/AdlN2untsZo/maxresdefault.jpg)](https://youtu.be/AdlN2untsZo)

▶️ **Episode 01:** [Snowflake Tutorial for Beginners: SnowPro Core + Interview Basics](https://youtu.be/AdlN2untsZo) · 📺 [All videos](https://www.youtube.com/@DeeptiBuilds/videos)

---

## Episodes

| Folder | Episode | Video |
|---|---|---|
| [`ep01-what-is-snowflake-architecture`](ep01-what-is-snowflake-architecture) | What Is Snowflake: architecture, micro-partitions, caches, warehouses, Query Profile | [▶️ Watch](https://youtu.be/AdlN2untsZo) |

New folders are added as new episodes go live.

## Episode 01: what you'll build and see

20 million fictional bookings, loaded twice: once in date order and once shuffled. Same data, very different performance, so you can see micro-partition pruning and the three caches yourself.

```mermaid
flowchart TB
    subgraph CS["Cloud services layer"]
        RC["Result cache"]; MD["Metadata<br/>(min/max per micro-partition)"]
    end
    subgraph CMP["Compute layer"]
        WH["Virtual warehouse FUND_WH<br/>X-Small · auto-suspend 60 s"]; LC["Warehouse (local disk) cache"]
    end
    subgraph ST["Storage layer"]
        B1[("BOOKINGS<br/>20M rows, date-ordered<br/>→ good pruning")]
        B2[("BOOKINGS_SHUFFLED<br/>same rows, random order<br/>→ scans almost everything")]
    end
    Q["Your query"] --> RC
    RC -- miss --> WH
    WH --> LC --> ST
    MD -. prunes partitions .-> ST
```

## Prerequisites

- A Snowflake account. A [free trial](https://signup.snowflake.com/) works; pick **Enterprise** if you want to try multi-cluster warehouses later in the series.
- A role that can use `SYSADMIN` (the scripts follow least privilege: `SYSADMIN` owns the database and warehouse, not `ACCOUNTADMIN`).
- Nothing to install. No secrets.

## How to run

```bash
git clone https://github.com/deept-agl/snowflake-fundamentals.git
```

Or inside Snowflake: Snowsight > **Projects > Workspaces > From Git repository**, paste this repo's URL, open the episode folder and run the files in order.

**Episode 01 run order**

| # | File | What happens |
|---|---|---|
| 1 | `00_setup.sql` | Creates warehouse `FUND_WH` (X-Small), database `SF_FUNDAMENTALS`, schema `EP01`, and the two 20M-row tables. Takes a few minutes, run once. |
| 2 | `01_warehouses.sql` | Create, inspect, resize, suspend and resume a warehouse. Every parameter and its default, warehouse states, and `USAGE` / `OPERATE` / `MODIFY` / `MONITOR` / `OWNERSHIP`. Block 8 is syntax reference for multi-cluster and query acceleration (Enterprise). |
| 3 | `02_pruning_and_caches.sql` | Clustering info and `EXPLAIN`, the same filter on both tables (few partitions vs nearly all), then a cold run, the result cache, the warehouse cache, and what's lost when the warehouse suspends. |
| 4 | `03_query_profile.sql` | A query with a filter, join, aggregate and sort, tagged with `QUERY_TAG`, plus its operator statistics as rows. |
| 5 | `99_cleanup.sql` | Drops this episode's schema and demo warehouses, and keeps the database and `FUND_WH` for the next episode. |

## Expected output

- `SYSTEM$CLUSTERING_INFORMATION` shows an average depth near 1 on `BOOKINGS` and much higher on `BOOKINGS_SHUFFLED`.
- The date filter scans a handful of partitions on `BOOKINGS` and almost all of them on `BOOKINGS_SHUFFLED`. Check it in Query Profile > TableScan, "Partitions scanned" vs "Partitions total".
- Re-running the exact same query shows **QUERY RESULT REUSE** with no warehouse time. Changing one alias misses the result cache but shows "Percentage scanned from cache".

## Troubleshooting

| Problem | Fix |
|---|---|
| Timings look the same everywhere | The result cache is answering. Run `ALTER SESSION SET USE_CACHED_RESULT = FALSE;` before comparing. |
| `LAST_QUERY_ID(-1)` returns the wrong query in `03` | You ran something in between. Paste the query ID from Query History instead. |
| Multi-cluster syntax fails | Multi-cluster warehouses need Enterprise edition. |
| Setup is slow | 20M rows on X-Small takes a few minutes. That's expected and stays within trial credits. |

## Cleanup

Run each episode's `99_cleanup.sql`. When you're done with the whole series:

```sql
DROP DATABASE IF EXISTS SF_FUNDAMENTALS;
DROP WAREHOUSE IF EXISTS FUND_WH;
```

## What you'll learn

- Snowflake's three-layer architecture: storage, compute, cloud services
- Virtual warehouses: sizes, auto-suspend, auto-resume, timeouts and privileges
- Micro-partitions, clustering depth and partition pruning
- Result cache vs warehouse cache vs metadata
- Reading Query Profile
## More from DeeptiBuilds

I build real Snowflake, data engineering and Gen AI projects every week and share the code here.

[![YouTube](https://img.shields.io/badge/YouTube-@DeeptiBuilds-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@DeeptiBuilds)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Deepti%20Agrawal-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/deeptiagrawal29)
[![Medium](https://img.shields.io/badge/Medium-Articles-000000?style=for-the-badge&logo=medium&logoColor=white)](https://medium.com/@deepti.agl2912)

If this helped, a ⭐ on the repo helps other people find it.
