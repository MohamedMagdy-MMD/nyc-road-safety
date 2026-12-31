-- Use an empty database. Pass SourceFile to sqlcmd.
SET NOCOUNT ON;
IF OBJECT_ID('staging.raw_collisions') IS NOT NULL THROW 51000, 'Choose an empty database.', 1;
EXEC('CREATE SCHEMA staging');
EXEC('CREATE SCHEMA core');
EXEC('CREATE SCHEMA analytics');
EXEC('CREATE SCHEMA reporting');
GO
CREATE TABLE staging.raw_collisions (
    [UNIQUE_KEY] nvarchar(500),
    [DATE] nvarchar(500),
    [TIME] nvarchar(500),
    [BOROUGH] nvarchar(500),
    [ZIP_CODE] nvarchar(500),
    [LATITUDE] nvarchar(500),
    [LONGITUDE] nvarchar(500),
    [LOCATION] nvarchar(500),
    [ON_STREET_NAME] nvarchar(500),
    [CROSS_STREET_NAME] nvarchar(500),
    [OFF_STREET_NAME] nvarchar(500),
    [PERSONS_INJURED] nvarchar(500),
    [PERSONS_KILLED] nvarchar(500),
    [PEDESTRIANS_INJURED] nvarchar(500),
    [PEDESTRIANS_KILLED] nvarchar(500),
    [CYCLISTS_INJURED] nvarchar(500),
    [CYCLISTS_KILLED] nvarchar(500),
    [MOTORISTS_INJURED] nvarchar(500),
    [MOTORISTS_KILLED] nvarchar(500),
    [VEHICLE_1_TYPE] nvarchar(500),
    [VEHICLE_2_TYPE] nvarchar(500),
    [VEHICLE_3_TYPE] nvarchar(500),
    [VEHICLE_4_TYPE] nvarchar(500),
    [VEHICLE_5_TYPE] nvarchar(500),
    [VEHICLE_1_FACTOR] nvarchar(500),
    [VEHICLE_2_FACTOR] nvarchar(500),
    [VEHICLE_3_FACTOR] nvarchar(500),
    [VEHICLE_4_FACTOR] nvarchar(500),
    [VEHICLE_5_FACTOR] nvarchar(500)
);
BULK INSERT staging.raw_collisions FROM '$(SourceFile)'
WITH (FORMAT='CSV', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
IF (SELECT COUNT(*) FROM staging.raw_collisions) <> 477732 THROW 51001,'Unexpected snapshot size.',1;
