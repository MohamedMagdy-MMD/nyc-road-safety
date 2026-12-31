SET NOCOUNT ON;
SELECT d.[year], COUNT(*) AS collisions, SUM(persons_injured) AS injured, SUM(persons_killed) AS fatalities
FROM analytics.fact_collision f JOIN analytics.dim_date d ON d.date_key=f.date_key
WHERE d.month_number IN (1,2) GROUP BY d.[year] ORDER BY d.[year];

SELECT hour_key, COUNT(*) AS collisions FROM analytics.fact_collision
GROUP BY hour_key ORDER BY collisions DESC;

SELECT TOP (10) b.borough, f.on_street, COUNT(*) AS collisions, SUM(f.total_casualties) AS casualties,
 ROUND(100.0*SUM(f.has_casualties)/COUNT(*),2) AS casualty_rate_pct
FROM analytics.fact_collision f JOIN analytics.dim_borough b ON b.borough_key=f.borough_key
WHERE b.borough<>'UNKNOWN' AND f.on_street IS NOT NULL
GROUP BY b.borough, f.on_street ORDER BY collisions DESC;

SELECT TOP (10) d.factor_name, COUNT(*) AS collisions,
 ROUND(100.0*SUM(f.has_casualties)/COUNT(*),2) AS casualty_rate_pct
FROM analytics.bridge_collision_factor b
JOIN analytics.fact_collision f ON f.collision_id=b.collision_id
JOIN analytics.dim_factor d ON d.factor_key=b.factor_key
WHERE d.factor_category<>'Not Reported'
GROUP BY d.factor_name ORDER BY collisions DESC;

SELECT * FROM reporting.vw_data_quality;
