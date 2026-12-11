-- NEISS product injury analysis (SQLite)
-- table: visits (output of notebook 01). SUM(weight) = national estimate of ED visits.

-- name: top_products
SELECT product_name,
       COUNT(*) AS sample_cases,
       ROUND(SUM(weight)) AS est_visits,
       ROUND(100.0 * SUM(weight * severe) / SUM(weight), 1) AS severe_pct
FROM visits
GROUP BY product_name
HAVING COUNT(*) >= 30
ORDER BY est_visits DESC
LIMIT 20;

-- name: severity_by_age
SELECT age_group,
       ROUND(SUM(weight)) AS est_visits,
       ROUND(100.0 * SUM(weight * severe) / SUM(weight), 1) AS severe_pct,
       ROUND(100.0 * SUM(weight * is_fall) / SUM(weight), 1) AS fall_pct
FROM visits
GROUP BY age_group
ORDER BY MIN(age_years);

-- name: top3_products_per_age
WITH p AS (
    SELECT age_group, product_name, ROUND(SUM(weight)) AS est_visits,
           ROW_NUMBER() OVER (PARTITION BY age_group ORDER BY SUM(weight) DESC) AS rn
    FROM visits
    GROUP BY age_group, product_name
)
SELECT age_group, rn AS rank, product_name, est_visits
FROM p
WHERE rn <= 3
ORDER BY age_group, rn;

-- name: product_yoy
WITH y AS (
    SELECT product_name, year, SUM(weight) AS est_visits
    FROM visits
    WHERE product_name IN (SELECT product_name FROM visits GROUP BY product_name ORDER BY SUM(weight) DESC LIMIT 10)
    GROUP BY product_name, year
)
SELECT product_name, year, ROUND(est_visits) AS est_visits,
       ROUND(100.0 * (est_visits - LAG(est_visits) OVER (PARTITION BY product_name ORDER BY year))
             / LAG(est_visits) OVER (PARTITION BY product_name ORDER BY year), 1) AS yoy_pct
FROM y
ORDER BY product_name, year;

-- name: location_alcohol
SELECT location_label,
       ROUND(SUM(weight)) AS est_visits,
       ROUND(100.0 * SUM(weight * alcohol_involvement) / SUM(weight), 1) AS alcohol_pct,
       ROUND(100.0 * SUM(weight * severe) / SUM(weight), 1) AS severe_pct
FROM visits
GROUP BY location_label
ORDER BY est_visits DESC;

-- name: older_adult_falls
SELECT product_name,
       ROUND(SUM(weight)) AS est_fall_visits,
       ROUND(100.0 * SUM(weight * severe) / SUM(weight), 1) AS severe_pct,
       ROUND(AVG(age_years), 1) AS avg_age
FROM visits
WHERE age_years >= 65 AND is_fall = 1
GROUP BY product_name
HAVING COUNT(*) >= 20
ORDER BY est_fall_visits DESC
LIMIT 15;
