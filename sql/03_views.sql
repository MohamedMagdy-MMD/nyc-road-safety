CREATE VIEW reporting.vw_contributing_factors AS
SELECT
    d.factor_name,
    d.factor_category,
    COUNT_BIG(*) AS associated_collisions,
    SUM(f.has_casualties) AS casualty_collisions,
    SUM(f.total_casualties) AS associated_casualties,
    ROUND(100.0 * SUM(f.has_casualties) /
        NULLIF(COUNT_BIG(*),0),2) AS casualty_rate_pct
FROM analytics.bridge_collision_factor b
JOIN analytics.fact_collision f
    ON b.collision_id = f.collision_id
JOIN analytics.dim_factor d
    ON b.factor_key = d.factor_key
GROUP BY d.factor_name, d.factor_category;
GO

CREATE VIEW reporting.vw_data_quality AS
SELECT
    COUNT_BIG(*) AS total_records,
    SUM(CASE WHEN b.borough = 'UNKNOWN'
        THEN 1 ELSE 0 END) AS missing_borough,
    SUM(CASE WHEN f.zip_code IS NULL
        THEN 1 ELSE 0 END) AS missing_zip_code,
    SUM(CASE WHEN f.coordinate_status = 'Missing'
        THEN 1 ELSE 0 END) AS missing_coordinates,
    SUM(CASE WHEN f.coordinate_status = 'Suspicious'
        THEN 1 ELSE 0 END) AS suspicious_coordinates,
    SUM(CASE WHEN d.factor_name IN ('UNKNOWN', 'UNSPECIFIED')
        THEN 1 ELSE 0 END) AS unreported_primary_factor,
    SUM(f.injury_count_mismatch) AS injury_count_mismatches,
    SUM(f.fatality_count_mismatch) AS fatality_count_mismatches
FROM analytics.fact_collision f
JOIN analytics.dim_borough b
    ON f.borough_key = b.borough_key
JOIN analytics.dim_factor d
    ON f.factor_key = d.factor_key;
GO

CREATE VIEW reporting.vw_executive_kpis AS
SELECT
    COUNT_BIG(*) AS total_collisions,
    SUM(persons_injured) AS total_injured,
    SUM(persons_killed) AS total_killed,
    SUM(total_casualties) AS total_casualties,
    SUM(is_fatal) AS fatal_collisions,
    SUM(is_injury) AS injury_collisions,
    SUM(has_casualties) AS casualty_collisions,
    SUM(vulnerable_user_collision) AS vulnerable_user_collisions,
    ROUND(100.0 * SUM(has_casualties) /
        NULLIF(COUNT_BIG(*),0),2) AS casualty_rate_pct,
    ROUND(100.0 * SUM(is_fatal) /
        NULLIF(COUNT_BIG(*),0),4) AS fatal_collision_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN coordinate_status = 'Valid'
        THEN 1 ELSE 0 END) /
        NULLIF(COUNT_BIG(*),0),2) AS geographic_coverage_pct
FROM analytics.fact_collision;
GO

CREATE VIEW reporting.vw_geographic_hotspots AS
SELECT
    b.borough,
    COUNT_BIG(*) AS total_collisions,
    SUM(f.persons_injured) AS total_injured,
    SUM(f.persons_killed) AS total_killed,
    SUM(f.has_casualties) AS casualty_collisions,
    ROUND(100.0 * SUM(f.has_casualties) /
        NULLIF(COUNT_BIG(*),0),2) AS casualty_rate_pct
FROM analytics.fact_collision f
JOIN analytics.dim_borough b
    ON f.borough_key = b.borough_key
GROUP BY b.borough;
GO

CREATE VIEW reporting.vw_hourly_risk AS
SELECT
    t.hour_key,
    t.hour_label,
    t.time_segment,
    d.weekday_number,
    d.weekday_name,
    d.day_type,
    COUNT_BIG(*) AS total_collisions,
    SUM(f.has_casualties) AS casualty_collisions,
    SUM(f.total_casualties) AS total_casualties,
    ROUND(100.0 * SUM(f.has_casualties) /
        NULLIF(COUNT_BIG(*),0),2) AS casualty_rate_pct
FROM analytics.fact_collision f
JOIN analytics.dim_time t ON f.hour_key = t.hour_key
JOIN analytics.dim_date d ON f.date_key = d.date_key
GROUP BY
    t.hour_key, t.hour_label, t.time_segment,
    d.weekday_number, d.weekday_name, d.day_type;
GO

CREATE VIEW reporting.vw_monthly_performance AS
WITH monthly AS (
    SELECT
        d.year_month_key,
        d.year_month,
        COUNT_BIG(*) AS total_collisions,
        SUM(f.persons_injured) AS total_injured,
        SUM(f.persons_killed) AS total_killed,
        SUM(f.has_casualties) AS casualty_collisions
    FROM analytics.fact_collision f
    JOIN analytics.dim_date d ON f.date_key = d.date_key
    GROUP BY d.year_month_key, d.year_month
)
SELECT *,
    LAG(total_collisions) OVER (
        ORDER BY year_month_key
    ) AS previous_month_collisions,
    ROUND(
        100.0 * (total_collisions -
            LAG(total_collisions) OVER (ORDER BY year_month_key))
        / NULLIF(LAG(total_collisions) OVER (
            ORDER BY year_month_key),0),2
    ) AS mom_growth_pct
FROM monthly;
GO

CREATE VIEW reporting.vw_road_user_impact AS
SELECT
    v.road_user,
    SUM(v.injured) AS total_injured,
    SUM(v.killed) AS total_killed,
    SUM(v.injured + v.killed) AS total_casualties
FROM analytics.fact_collision f
CROSS APPLY (
    VALUES
    ('Pedestrians', pedestrians_injured, pedestrians_killed),
    ('Cyclists', cyclists_injured, cyclists_killed),
    ('Motorists', motorists_injured, motorists_killed)
) v(road_user, injured, killed)
GROUP BY v.road_user;
GO

CREATE VIEW reporting.vw_street_hotspots AS
SELECT
    b.borough,
    f.on_street,
    COUNT_BIG(*) AS total_collisions,
    SUM(f.total_casualties) AS total_casualties,
    SUM(f.has_casualties) AS casualty_collisions,
    SUM(f.is_fatal) AS fatal_collisions
FROM analytics.fact_collision f
JOIN analytics.dim_borough b
    ON f.borough_key = b.borough_key
WHERE f.on_street IS NOT NULL
  AND b.borough <> 'UNKNOWN'
GROUP BY b.borough, f.on_street;
GO

CREATE VIEW reporting.vw_vehicle_performance AS
SELECT
    v.vehicle_type,
    COUNT_BIG(*) AS total_collisions,
    SUM(f.has_casualties) AS casualty_collisions,
    SUM(f.total_casualties) AS total_casualties,
    ROUND(100.0 * SUM(f.has_casualties) /
        NULLIF(COUNT_BIG(*),0),2) AS casualty_rate_pct
FROM analytics.fact_collision f
JOIN analytics.dim_vehicle v
    ON f.vehicle_key = v.vehicle_key
GROUP BY v.vehicle_type;
GO
