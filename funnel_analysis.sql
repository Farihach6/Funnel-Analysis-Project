/* ============================================================
   LOGICSTACK DATA ANALYSIS INTERNSHIP - WEEK 4
   Funnel Analysis (SQL + Power BI)
   Dataset: client_site_dataset.csv  (loaded as table: client_site_data)

   NOTE ON THE FUNNEL:
   The brief describes a 5-step funnel (Visit, Session Start, Product View,
   Action/Click, Purchase), but the dataset only contains 4 distinct event
   types: Browse, Add to Cart, Checkout, Purchase.
   Mapping used throughout this script:
     Visit + Session Start + Product View  -> Browse
     Action / Click / Interaction          -> Add to Cart
     (Checkout treated as an extra real step between cart and purchase)
     Purchase                              -> Purchase
   This is stated as an assumption because the raw data does not
   distinguish "visit" from "product view" as separate events.
   ============================================================ */


/* ------------------------------------------------------------
   TASK 1: DATA EXPLORATION
   ------------------------------------------------------------ */

-- 1.1 Total rows in the dataset
SELECT COUNT(*) AS total_rows
FROM client_site_data;

-- 1.2 Unique users
SELECT COUNT(DISTINCT user_id) AS unique_users
FROM client_site_data;

-- 1.3 Unique sessions
SELECT COUNT(DISTINCT session_id) AS unique_sessions
FROM client_site_data;

-- 1.4 List all event types
SELECT DISTINCT event
FROM client_site_data;


/* ------------------------------------------------------------
   TASK 2: FUNNEL STAGE ANALYSIS
   ------------------------------------------------------------ */

-- 2.1 Count total events by type
SELECT event, COUNT(*) AS total_events
FROM client_site_data
GROUP BY event
ORDER BY total_events DESC;

-- 2.2 Count unique users per event type (funnel stage)
SELECT event, COUNT(DISTINCT user_id) AS unique_users
FROM client_site_data
GROUP BY event
ORDER BY unique_users DESC;

-- 2.3 Conversion from view (Browse) -> Purchase
SELECT
    COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END) AS browsed_users,
    COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END) AS purchased_users,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END)
              / COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END), 2
    ) AS browse_to_purchase_conversion_pct
FROM client_site_data;


/* ------------------------------------------------------------
   TASK 3: REVENUE ANALYSIS
   (Revenue only has non-zero values on Purchase rows)
   ------------------------------------------------------------ */

-- 3.1 Total revenue
SELECT ROUND(SUM(revenue), 2) AS total_revenue
FROM client_site_data;

-- 3.2 Revenue by region
SELECT region, ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY region
ORDER BY revenue DESC;

-- 3.3 Revenue by channel
SELECT channel, ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY channel
ORDER BY revenue DESC;

-- 3.4 Revenue by device
SELECT device, ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY device
ORDER BY revenue DESC;


/* ------------------------------------------------------------
   TASK 4: BUSINESS INSIGHTS QUERIES
   ------------------------------------------------------------ */

-- 4.1 Top 5 users by revenue
SELECT user_id, ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY user_id
ORDER BY revenue DESC
LIMIT 5;

-- 4.2 Best performing channel (by revenue AND conversion rate)
SELECT
    channel,
    COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END) AS browsers,
    COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END) AS purchasers,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END)
              / COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END), 2
    ) AS conversion_pct,
    ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY channel
ORDER BY conversion_pct DESC;

-- 4.3 Highest revenue region
SELECT region, ROUND(SUM(revenue), 2) AS revenue
FROM client_site_data
GROUP BY region
ORDER BY revenue DESC
LIMIT 1;

-- 4.4 Device with highest conversion rate
SELECT
    device,
    COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END) AS browsers,
    COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END) AS purchasers,
    ROUND(
        100.0 * COUNT(DISTINCT CASE WHEN event = 'Purchase' THEN user_id END)
              / COUNT(DISTINCT CASE WHEN event = 'Browse'   THEN user_id END), 2
    ) AS conversion_pct
FROM client_site_data
GROUP BY device
ORDER BY conversion_pct DESC;


/* ------------------------------------------------------------
   TASK 5: DROP-OFF ANALYSIS
   ------------------------------------------------------------ */

-- 5.1 Users remaining at each funnel stage (find where the biggest drop happens)
SELECT
    COUNT(DISTINCT CASE WHEN event = 'Browse'      THEN user_id END) AS browse_users,
    COUNT(DISTINCT CASE WHEN event = 'Add to Cart' THEN user_id END) AS cart_users,
    COUNT(DISTINCT CASE WHEN event = 'Checkout'    THEN user_id END) AS checkout_users,
    COUNT(DISTINCT CASE WHEN event = 'Purchase'    THEN user_id END) AS purchase_users
FROM client_site_data;

-- 5.2 Event type with the lowest conversion into the NEXT stage
-- (run 5.1 first, then compute stage-over-stage % drop in Excel/Power BI, e.g.:
--   Browse -> Cart      drop %
--   Cart   -> Checkout  drop %
--   Checkout -> Purchase drop %
-- Based on this dataset: Browse->Cart ~30.5% drop, Cart->Checkout ~50.3% drop,
-- Checkout->Purchase ~71.0% drop -> Checkout->Purchase is the biggest leak.)
