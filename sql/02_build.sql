SET NOCOUNT ON;
SET XACT_ABORT ON;
SET LANGUAGE us_english;
SET DATEFIRST 1;
BEGIN TRANSACTION;
WITH parsed AS (
 SELECT *, TRY_CONVERT(float,NULLIF(latitude,'')) AS lat, TRY_CONVERT(float,NULLIF(longitude,'')) AS lon
 FROM staging.raw_collisions
), classified AS (
 SELECT *, CASE WHEN lat IS NULL OR lon IS NULL THEN 'Missing'
                WHEN lat BETWEEN 40.4 AND 41 AND lon BETWEEN -74.3 AND -73.6 THEN 'Valid'
                ELSE 'Suspicious' END AS coordinate_status
 FROM parsed
)
SELECT CONVERT(int,UNIQUE_KEY) AS collision_id, CONVERT(date,[DATE],101) AS collision_date,
    CONVERT(time(0),[TIME]) AS collision_time, COALESCE(NULLIF(UPPER(LTRIM(RTRIM(REPLACE([BOROUGH],CHAR(13),'')))), ''),'UNKNOWN') AS borough, NULLIF(zip_code,'') AS zip_code,
    CASE WHEN coordinate_status='Valid' THEN lat END AS latitude,
    CASE WHEN coordinate_status='Valid' THEN lon END AS longitude,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([ON_STREET_NAME],CHAR(13),'')))), '') AS on_street,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([CROSS_STREET_NAME],CHAR(13),'')))), '') AS cross_street,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([OFF_STREET_NAME],CHAR(13),'')))), '') AS off_street,
    COALESCE(CONVERT(int,[PERSONS_INJURED]),0) AS persons_injured,
    COALESCE(CONVERT(int,[PERSONS_KILLED]),0) AS persons_killed,
    COALESCE(CONVERT(int,[PEDESTRIANS_INJURED]),0) AS pedestrians_injured,
    COALESCE(CONVERT(int,[PEDESTRIANS_KILLED]),0) AS pedestrians_killed,
    COALESCE(CONVERT(int,[CYCLISTS_INJURED]),0) AS cyclists_injured,
    COALESCE(CONVERT(int,[CYCLISTS_KILLED]),0) AS cyclists_killed,
    COALESCE(CONVERT(int,[MOTORISTS_INJURED]),0) AS motorists_injured,
    COALESCE(CONVERT(int,[MOTORISTS_KILLED]),0) AS motorists_killed,
    COALESCE(NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_1_TYPE],CHAR(13),'')))), ''),'UNKNOWN') AS vehicle_1_type,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_2_TYPE],CHAR(13),'')))), '') AS vehicle_2_type,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_3_TYPE],CHAR(13),'')))), '') AS vehicle_3_type,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_4_TYPE],CHAR(13),'')))), '') AS vehicle_4_type,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_5_TYPE],CHAR(13),'')))), '') AS vehicle_5_type,
    COALESCE(NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_1_FACTOR],CHAR(13),'')))), ''),'UNKNOWN') AS vehicle_1_factor,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_2_FACTOR],CHAR(13),'')))), '') AS vehicle_2_factor,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_3_FACTOR],CHAR(13),'')))), '') AS vehicle_3_factor,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_4_FACTOR],CHAR(13),'')))), '') AS vehicle_4_factor,
    NULLIF(UPPER(LTRIM(RTRIM(REPLACE([VEHICLE_5_FACTOR],CHAR(13),'')))), '') AS vehicle_5_factor, coordinate_status
INTO core.collisions FROM classified;
CREATE UNIQUE CLUSTERED INDEX ux_core ON core.collisions(collision_id);

WITH dates AS (
 SELECT DISTINCT collision_date AS d FROM core.collisions
)
SELECT CONVERT(int,CONVERT(char(8),d,112)) AS date_key,d AS full_date,YEAR(d) AS [year],
 DATEPART(quarter,d) AS [quarter], MONTH(d) AS month_number,DATENAME(month,d) AS month_name,
 YEAR(d)*100+MONTH(d) AS year_month_key,CONVERT(char(7),d,126) AS year_month,
 DATENAME(weekday,d) AS weekday_name,DATEPART(weekday,d) AS weekday_number,
 CASE WHEN DATEPART(weekday,d)>5 THEN 'Weekend' ELSE 'Weekday' END AS day_type
INTO analytics.dim_date FROM dates;
CREATE UNIQUE CLUSTERED INDEX ux_date ON analytics.dim_date(date_key);

CREATE TABLE analytics.dim_time (hour_key int PRIMARY KEY, hour_label nvarchar(150) NOT NULL, time_segment nvarchar(150) NOT NULL);
INSERT INTO analytics.dim_time VALUES
    (0, N'00:00', N'Night'),
    (1, N'01:00', N'Night'),
    (2, N'02:00', N'Night'),
    (3, N'03:00', N'Night'),
    (4, N'04:00', N'Night'),
    (5, N'05:00', N'Night'),
    (6, N'06:00', N'Morning'),
    (7, N'07:00', N'Morning'),
    (8, N'08:00', N'Morning'),
    (9, N'09:00', N'Morning'),
    (10, N'10:00', N'Midday'),
    (11, N'11:00', N'Midday'),
    (12, N'12:00', N'Midday'),
    (13, N'13:00', N'Midday'),
    (14, N'14:00', N'Midday'),
    (15, N'15:00', N'Midday'),
    (16, N'16:00', N'Evening'),
    (17, N'17:00', N'Evening'),
    (18, N'18:00', N'Evening'),
    (19, N'19:00', N'Evening'),
    (20, N'20:00', N'Night'),
    (21, N'21:00', N'Night'),
    (22, N'22:00', N'Night'),
    (23, N'23:00', N'Night');

CREATE TABLE analytics.dim_factor (factor_key int PRIMARY KEY, factor_name nvarchar(150) NOT NULL, factor_category nvarchar(150) NOT NULL);
INSERT INTO analytics.dim_factor VALUES
    (1, N'ANIMALS ACTION', N'Other Reported Factors'),
    (2, N'BRAKES DEFECTIVE', N'Other Reported Factors'),
    (3, N'TRAFFIC CONTROL DEVICE IMPROPER/NON-WORKING', N'Driving Behavior'),
    (4, N'WINDSHIELD INADEQUATE', N'Other Reported Factors'),
    (5, N'SHOULDERS DEFECTIVE/IMPROPER', N'Other Reported Factors'),
    (6, N'LOST CONSCIOUSNESS', N'Other Reported Factors'),
    (7, N'PHYSICAL DISABILITY', N'Other Reported Factors'),
    (8, N'GLARE', N'Other Reported Factors'),
    (9, N'DRIVERLESS/RUNAWAY VEHICLE', N'Other Reported Factors'),
    (10, N'REACTION TO OTHER UNINVOLVED VEHICLE', N'Other Reported Factors'),
    (11, N'CELL PHONE (HANDS-FREE)', N'Other Reported Factors'),
    (12, N'FAILURE TO KEEP RIGHT', N'Other Reported Factors'),
    (13, N'AGGRESSIVE DRIVING/ROAD RAGE', N'Other Reported Factors'),
    (14, N'PRESCRIPTION MEDICATION', N'Other Reported Factors'),
    (15, N'FAILURE TO YIELD RIGHT-OF-WAY', N'Driving Behavior'),
    (16, N'DRIVER INATTENTION/DISTRACTION', N'Driver Attention'),
    (17, N'TRAFFIC CONTROL DISREGARDED', N'Driving Behavior'),
    (18, N'BACKING UNSAFELY', N'Driving Behavior'),
    (19, N'DRUGS (ILLEGAL)', N'Impairment'),
    (20, N'FOLLOWING TOO CLOSELY', N'Driving Behavior'),
    (21, N'OTHER ELECTRONIC DEVICE', N'Other Reported Factors'),
    (22, N'LANE MARKING IMPROPER/INADEQUATE', N'Driving Behavior'),
    (23, N'ALCOHOL INVOLVEMENT', N'Impairment'),
    (24, N'VIEW OBSTRUCTED/LIMITED', N'Other Reported Factors'),
    (25, N'OVERSIZED VEHICLE', N'Other Reported Factors'),
    (26, N'PASSING OR LANE USAGE IMPROPER', N'Driving Behavior'),
    (27, N'PEDESTRIAN/BICYCLIST/OTHER PEDESTRIAN ERROR/CONFUSION', N'Other Reported Factors'),
    (28, N'PAVEMENT SLIPPERY', N'Road and Weather'),
    (29, N'OUTSIDE CAR DISTRACTION', N'Driver Attention'),
    (30, N'FATIGUED/DROWSY', N'Fatigue'),
    (31, N'STEERING FAILURE', N'Other Reported Factors'),
    (32, N'OTHER VEHICULAR', N'Other Reported Factors'),
    (33, N'UNKNOWN', N'Not Reported'),
    (34, N'UNSPECIFIED', N'Not Reported'),
    (35, N'OBSTRUCTION/DEBRIS', N'Other Reported Factors'),
    (36, N'TURNING IMPROPERLY', N'Driving Behavior'),
    (37, N'UNSAFE LANE CHANGING', N'Driving Behavior'),
    (38, N'FELL ASLEEP', N'Other Reported Factors'),
    (39, N'PASSENGER DISTRACTION', N'Driver Attention'),
    (40, N'TIRE FAILURE/INADEQUATE', N'Other Reported Factors'),
    (41, N'UNSAFE SPEED', N'Driving Behavior'),
    (42, N'PAVEMENT DEFECTIVE', N'Road and Weather'),
    (43, N'ILLNESS', N'Other Reported Factors'),
    (44, N'ACCELERATOR DEFECTIVE', N'Other Reported Factors'),
    (45, N'OTHER LIGHTING DEFECTS', N'Other Reported Factors'),
    (46, N'HEADLIGHTS DEFECTIVE', N'Other Reported Factors'),
    (47, N'DRIVER INEXPERIENCE', N'Other Reported Factors'),
    (48, N'TOW HITCH DEFECTIVE', N'Other Reported Factors'),
    (49, N'CELL PHONE (HAND-HELD)', N'Other Reported Factors');

CREATE TABLE analytics.dim_vehicle (vehicle_key int PRIMARY KEY, vehicle_type nvarchar(150) NOT NULL);
INSERT INTO analytics.dim_vehicle VALUES
    (1, N'LARGE COM VEH(6 OR MORE TIRES)'),
    (2, N'UNKNOWN'),
    (3, N'PASSENGER VEHICLE'),
    (4, N'BUS'),
    (5, N'LIVERY VEHICLE'),
    (6, N'FIRE TRUCK'),
    (7, N'PICK-UP TRUCK'),
    (8, N'SPORT UTILITY/STATION WAGON'),
    (9, N'MOTORCYCLE'),
    (10, N'BICYCLE'),
    (11, N'OTHER'),
    (12, N'SMALL COM VEH(4 TIRES)'),
    (13, N'VAN'),
    (14, N'PEDICAB'),
    (15, N'AMBULANCE'),
    (16, N'TAXI'),
    (17, N'SCOOTER');

CREATE TABLE analytics.dim_borough (borough_key int PRIMARY KEY, borough nvarchar(150) NOT NULL);
INSERT INTO analytics.dim_borough VALUES
    (1, N'BROOKLYN'),
    (2, N'MANHATTAN'),
    (3, N'STATEN ISLAND'),
    (4, N'UNKNOWN'),
    (5, N'QUEENS'),
    (6, N'BRONX');

SELECT c.collision_id, d.date_key, DATEPART(hour,c.collision_time) AS hour_key,
 b.borough_key,v.vehicle_key,f.factor_key,c.zip_code,c.latitude,c.longitude,
 c.on_street,c.cross_street,c.off_street,c.coordinate_status,
 c.persons_injured, c.persons_killed, c.pedestrians_injured, c.pedestrians_killed, c.cyclists_injured, c.cyclists_killed, c.motorists_injured, c.motorists_killed,
 persons_injured+persons_killed AS total_casualties,
 CASE WHEN persons_killed>0 THEN 'Fatal' WHEN persons_injured>0 THEN 'Injury'
 ELSE 'No Reported Casualties' END AS severity,
 IIF(persons_killed>0,1,0) AS is_fatal,
 IIF(persons_injured>0,1,0) AS is_injury,
 IIF(persons_injured+persons_killed>0,1,0) AS has_casualties,
 IIF(pedestrians_injured+pedestrians_killed+cyclists_injured+cyclists_killed>0,1,0) AS vulnerable_user_collision,
 IIF(persons_injured<>pedestrians_injured+cyclists_injured+motorists_injured,1,0) AS injury_count_mismatch,
 IIF(persons_killed<>pedestrians_killed+cyclists_killed+motorists_killed,1,0) AS fatality_count_mismatch
INTO analytics.fact_collision
FROM core.collisions c
JOIN analytics.dim_date d ON d.full_date=c.collision_date
JOIN analytics.dim_borough b ON b.borough=c.borough
JOIN analytics.dim_vehicle v ON v.vehicle_type=c.vehicle_1_type
JOIN analytics.dim_factor f ON f.factor_name=c.vehicle_1_factor;
CREATE UNIQUE CLUSTERED INDEX ux_fact ON analytics.fact_collision(collision_id);
CREATE INDEX ix_date_borough ON analytics.fact_collision(date_key,borough_key,hour_key);

SELECT DISTINCT c.collision_id,f.factor_key INTO analytics.bridge_collision_factor
FROM core.collisions c
CROSS APPLY (VALUES (vehicle_1_factor),(vehicle_2_factor),(vehicle_3_factor),
                    (vehicle_4_factor),(vehicle_5_factor)) AS x(factor_name)
JOIN analytics.dim_factor f ON x.factor_name=f.factor_name;
CREATE UNIQUE CLUSTERED INDEX ux_bridge ON analytics.bridge_collision_factor(factor_key,collision_id);
IF (SELECT COUNT(*) FROM analytics.fact_collision)<>477732 THROW 51002,'Check dimension matches.',1;
COMMIT;
