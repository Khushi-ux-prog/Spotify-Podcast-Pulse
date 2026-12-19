-- =====================================================================
-- analysis.sql
-- Podcast Video-First Discovery Feed A/B Test (EXP-PODVID-014)
-- Database: SQLite
-- Tables used: users_experiment_map, daily_user_activity
-- (Load the two CSV files into these table names before running)
-- =====================================================================


-- =====================================================================
-- STEP 1: AUDIT AND CLEAN THE DATA
-- =====================================================================

-- 1.1 Starting row counts (our "before" numbers)
SELECT 'users' AS table_name, COUNT(*) AS total_rows
FROM users_experiment_map
UNION ALL
SELECT 'activity', COUNT(*)
FROM daily_user_activity;


-- 1.2 Unmatched users: activity rows whose User_ID is not in the users file
-- We cannot tell which group these users belong to, so they will be removed
SELECT COUNT(*) AS unmatched_rows
FROM daily_user_activity a
LEFT JOIN users_experiment_map u
       ON a.User_ID = u.User_ID
WHERE u.User_ID IS NULL;


-- 1.3 Duplicate user-days: extra copies of the same user on the same day
-- Row number 1 is the one we keep, rows 2 and above are extra copies
SELECT COUNT(*) AS extra_copies
FROM (
    SELECT ROW_NUMBER() OVER (PARTITION BY User_ID, Date ORDER BY Date) AS rn
    FROM daily_user_activity
)
WHERE rn > 1;


-- 1.4 Empty podcast minutes
-- These are kept, but counted and reported
SELECT COUNT(*) AS empty_podcast_minutes
FROM daily_user_activity
WHERE Podcast_Minutes_Listened IS NULL;


-- 1.5 Too-high podcast minutes (a day only has 1,440 minutes)
SELECT COUNT(*) AS too_high_rows
FROM daily_user_activity
WHERE Podcast_Minutes_Listened > 1440;


-- 1.6 Region names
-- Before: every way Region is written, with the number of users
SELECT Region, COUNT(*) AS users
FROM users_experiment_map
GROUP BY Region
ORDER BY Region;

-- After: remove extra spaces and make everything upper case
SELECT UPPER(TRIM(Region)) AS region_clean, COUNT(*) AS users
FROM users_experiment_map
GROUP BY UPPER(TRIM(Region))
ORDER BY region_clean;


-- 1.7 Empty account age (left empty, not filled in)
SELECT COUNT(*) AS empty_account_age
FROM users_experiment_map
WHERE Account_Age_Days IS NULL;


-- 1.7b Users with no activity at all (no rows in the activity table)
-- They must still be counted in the analysis, with zeros
SELECT COUNT(*) AS users_with_no_activity
FROM users_experiment_map u
LEFT JOIN daily_user_activity a
       ON u.User_ID = a.User_ID
WHERE a.User_ID IS NULL;


-- 1.8 Cleaning log: rows left after each step, in this order
WITH deduped AS (
    -- Number the rows for each user + day
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY User_ID, Date ORDER BY Date) AS rn
    FROM daily_user_activity
),
no_dupes AS (
    -- Step A: keep only one row for each user + day
    SELECT * FROM deduped WHERE rn = 1
),
matched AS (
    -- Step B: keep only users that exist in the users file
    SELECT n.*
    FROM no_dupes n
    INNER JOIN users_experiment_map u ON n.User_ID = u.User_ID
),
final_rows AS (
    -- Step C: remove too-high podcast minutes (empty values are kept)
    SELECT *
    FROM matched
    WHERE Podcast_Minutes_Listened IS NULL
       OR Podcast_Minutes_Listened <= 1440
),
log AS (
    -- Put the row counts together, one line per step
    SELECT 1 AS step_no, 'Start' AS step, COUNT(*) AS rows_left
    FROM daily_user_activity
    UNION ALL
    SELECT 2, 'After removing duplicate user-days', COUNT(*) FROM no_dupes
    UNION ALL
    SELECT 3, 'After removing unmatched users', COUNT(*) FROM matched
    UNION ALL
    SELECT 4, 'After removing too-high podcast minutes', COUNT(*) FROM final_rows
)
-- Show rows left, and how many each step removed
SELECT step,
       rows_left,
       LAG(rows_left) OVER (ORDER BY step_no) - rows_left AS rows_removed
FROM log
ORDER BY step_no;


-- =====================================================================
-- STEP 2: VALIDATE THE EXPERIMENT
-- =====================================================================

-- 2.0 Users table with clean Region names
-- (the SRM and balance tests are then done in Python)
SELECT User_ID,
       Variant,
       UPPER(TRIM(Region)) AS Region,
       Premium_Status,
       Account_Age_Days
FROM users_experiment_map;


-- =====================================================================
-- STEP 3: BUILD THE USER-LEVEL TABLE (one row per user)
-- =====================================================================

WITH clean_users AS (
    -- Users table with Region fixed to 5 clean names
    SELECT User_ID,
           Variant,
           CASE UPPER(TRIM(Region))
               WHEN 'NORTH AMERICA' THEN 'North America'
               WHEN 'EUROPE'        THEN 'Europe'
               WHEN 'LATAM'         THEN 'LATAM'
               WHEN 'APAC'          THEN 'APAC'
               WHEN 'MEA'           THEN 'MEA'
           END AS Region,
           Premium_Status,
           Account_Age_Days
    FROM users_experiment_map
),
deduped_activity AS (
    -- Number the rows for each user + day
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY User_ID, Date ORDER BY Date) AS rn
    FROM daily_user_activity
),
clean_activity AS (
    -- Keep one row per user-day, and remove too-high podcast minutes
    SELECT User_ID, Date,
           Podcast_Minutes_Listened AS podcast_min,
           Music_Minutes_Listened   AS music_min,
           Discovery_Feed_Clicks    AS clicks,
           App_Crashes              AS crashes
    FROM deduped_activity
    WHERE rn = 1
      AND (Podcast_Minutes_Listened IS NULL OR Podcast_Minutes_Listened <= 1440)
),
user_metrics AS (
    -- One row per user
    -- LEFT JOIN keeps users with no activity (they become zeros)
    -- Every metric is the 14-day total divided by 14 (so it is per day)
    SELECT u.User_ID, u.Variant, u.Region, u.Premium_Status, u.Account_Age_Days,
           COALESCE(SUM(a.podcast_min), 0) / 14.0 AS avg_daily_podcast_min,
           COALESCE(SUM(a.music_min), 0)   / 14.0 AS avg_daily_music_min,
           COALESCE(SUM(a.clicks), 0)      / 14.0 AS avg_daily_clicks,
           COALESCE(SUM(a.crashes), 0)     / 14.0 AS avg_daily_crashes,
           COUNT(a.Date)                   / 14.0 AS active_day_rate,
           COALESCE(SUM(CASE WHEN a.podcast_min > 0 THEN 1 ELSE 0 END), 0) AS podcast_days
    FROM clean_users u
    LEFT JOIN clean_activity a ON u.User_ID = a.User_ID
    GROUP BY u.User_ID, u.Variant, u.Region, u.Premium_Status, u.Account_Age_Days
)
SELECT * FROM user_metrics;


-- 3.3 Summary by variant: average of each metric for each group
WITH clean_users AS (
    -- Users table with Region fixed to 5 clean names
    SELECT User_ID,
           Variant,
           CASE UPPER(TRIM(Region))
               WHEN 'NORTH AMERICA' THEN 'North America'
               WHEN 'EUROPE'        THEN 'Europe'
               WHEN 'LATAM'         THEN 'LATAM'
               WHEN 'APAC'          THEN 'APAC'
               WHEN 'MEA'           THEN 'MEA'
           END AS Region,
           Premium_Status,
           Account_Age_Days
    FROM users_experiment_map
),
deduped_activity AS (
    -- Number the rows for each user + day
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY User_ID, Date ORDER BY Date) AS rn
    FROM daily_user_activity
),
clean_activity AS (
    -- Keep one row per user-day, and remove too-high podcast minutes
    SELECT User_ID, Date,
           Podcast_Minutes_Listened AS podcast_min,
           Music_Minutes_Listened   AS music_min,
           Discovery_Feed_Clicks    AS clicks,
           App_Crashes              AS crashes
    FROM deduped_activity
    WHERE rn = 1
      AND (Podcast_Minutes_Listened IS NULL OR Podcast_Minutes_Listened <= 1440)
),
user_metrics AS (
    -- One row per user
    -- LEFT JOIN keeps users with no activity (they become zeros)
    -- Every metric is the 14-day total divided by 14 (so it is per day)
    SELECT u.User_ID, u.Variant, u.Region, u.Premium_Status, u.Account_Age_Days,
           COALESCE(SUM(a.podcast_min), 0) / 14.0 AS avg_daily_podcast_min,
           COALESCE(SUM(a.music_min), 0)   / 14.0 AS avg_daily_music_min,
           COALESCE(SUM(a.clicks), 0)      / 14.0 AS avg_daily_clicks,
           COALESCE(SUM(a.crashes), 0)     / 14.0 AS avg_daily_crashes,
           COUNT(a.Date)                   / 14.0 AS active_day_rate,
           COALESCE(SUM(CASE WHEN a.podcast_min > 0 THEN 1 ELSE 0 END), 0) AS podcast_days
    FROM clean_users u
    LEFT JOIN clean_activity a ON u.User_ID = a.User_ID
    GROUP BY u.User_ID, u.Variant, u.Region, u.Premium_Status, u.Account_Age_Days
)
SELECT Variant,
       COUNT(*)                             AS users,
       ROUND(AVG(avg_daily_podcast_min), 2) AS mean_podcast_min,
       ROUND(AVG(avg_daily_clicks), 3)      AS mean_clicks,
       ROUND(AVG(avg_daily_crashes), 4)     AS mean_crashes
FROM user_metrics
GROUP BY Variant;
