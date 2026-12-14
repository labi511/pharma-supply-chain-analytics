-- USAID health-commodity shipments: cleaning + analysis (SQLite)
-- Import data/scms_shipments.csv as a table named scms_shipments, then run.

-- STEP 0: Clean. Turn '2-Jun-06' into real dates and text freight/weight into NULL.
DROP VIEW IF EXISTS shipments;
CREATE VIEW shipments AS
SELECT id, country,
  COALESCE(NULLIF(NULLIF(shipment_mode,''),'N/A'),'Not recorded') AS shipment_mode,
  product_group, vendor,
  printf('20%s-%02d-%02d', substr(scheduled_date,-2),
    (instr('JanFebMarAprMayJunJulAugSepOctNovDec', substr(scheduled_date,-6,3))+2)/3,
    CAST(scheduled_date AS INTEGER)) AS scheduled_date,
  printf('20%s-%02d-%02d', substr(delivered_date,-2),
    (instr('JanFebMarAprMayJunJulAugSepOctNovDec', substr(delivered_date,-6,3))+2)/3,
    CAST(delivered_date AS INTEGER)) AS delivered_date,
  CAST(quantity AS INTEGER) AS quantity,
  CAST(value_usd AS REAL) AS value_usd,
  CASE WHEN weight_kg GLOB '[0-9]*' THEN CAST(weight_kg AS REAL) END AS weight_kg,
  CASE WHEN freight_usd GLOB '[0-9]*' THEN CAST(freight_usd AS REAL) END AS freight_usd
FROM scms_shipments;

-- Q1: Headline KPIs
SELECT COUNT(*) AS shipments,
  ROUND(SUM(value_usd)) AS total_value_usd,
  ROUND(SUM(freight_usd)) AS recorded_freight_usd,
  ROUND(100.0*AVG(delivered_date <= scheduled_date),2) AS on_time_pct
FROM shipments;

-- Q2: Which shipment mode is most reliable, and what does a kg cost?
SELECT shipment_mode, COUNT(*) AS shipments,
  ROUND(100.0*AVG(delivered_date <= scheduled_date),2) AS on_time_pct,
  ROUND(SUM(CASE WHEN weight_kg>0 THEN freight_usd END)
      / SUM(CASE WHEN freight_usd IS NOT NULL THEN NULLIF(weight_kg,0) END),2) AS freight_per_kg
FROM shipments GROUP BY shipment_mode ORDER BY shipments DESC;

-- Q3: Top 10 countries by value
SELECT country, COUNT(*) AS shipments, ROUND(SUM(value_usd)) AS value_usd,
  ROUND(100.0*AVG(delivered_date <= scheduled_date),2) AS on_time_pct
FROM shipments GROUP BY country ORDER BY value_usd DESC LIMIT 10;

-- Q4: Vendors with the highest late rate (at least 50 shipments)
SELECT vendor, COUNT(*) AS shipments,
  SUM(delivered_date > scheduled_date) AS late_shipments,
  ROUND(100.0*AVG(delivered_date > scheduled_date),2) AS late_pct
FROM shipments GROUP BY vendor HAVING COUNT(*) >= 50
ORDER BY late_pct DESC LIMIT 10;

-- Q5: Yearly trend with year-over-year change (CTE + window function)
WITH yearly AS (
  SELECT substr(delivered_date,1,4) AS year, COUNT(*) AS shipments,
    SUM(value_usd) AS value_usd,
    100.0*AVG(delivered_date <= scheduled_date) AS on_time_pct
  FROM shipments GROUP BY year)
SELECT year, shipments, ROUND(value_usd) AS value_usd, ROUND(on_time_pct,2) AS on_time_pct,
  ROUND(100.0*(value_usd/LAG(value_usd) OVER (ORDER BY year)-1),1) AS value_change_pct
FROM yearly ORDER BY year;

-- Q6: Rank product groups by value (window function)
SELECT RANK() OVER (ORDER BY SUM(value_usd) DESC) AS value_rank, product_group,
  COUNT(*) AS shipments, ROUND(SUM(value_usd)) AS value_usd,
  ROUND(100.0*AVG(delivered_date <= scheduled_date),2) AS on_time_pct
FROM shipments GROUP BY product_group ORDER BY value_rank;
