
WITH AggregatedData AS
(
    SELECT
        location,
        System.Timestamp() AS timestamp,
        AVG(iceThickness) AS avgIceThickness,
        MIN(iceThickness) AS minIceThickness,
        MAX(iceThickness) AS maxIceThickness,
        AVG(surfaceTemperature) AS avgSurfaceTemperature,
        MIN(surfaceTemperature) AS minSurfaceTemperature,
        MAX(surfaceTemperature) AS maxSurfaceTemperature,
        MAX(snowAccumulation) AS maxSnowAccumulation,
        AVG(externalTemperature) AS avgExternalTemperature,
        COUNT(*) AS readingCount
    FROM SensorInput TIMESTAMP BY timestamp
    GROUP BY
        location,
        TumblingWindow(minute, 5)
),

ProcessedData AS
(
    SELECT
        CONCAT(location, '-', CAST(timestamp AS nvarchar(max))) AS id,
        *,
        CASE
            WHEN avgIceThickness >= 30
                AND avgSurfaceTemperature <= -2 THEN 'Safe'
            WHEN avgIceThickness >= 25
                AND avgSurfaceTemperature <= 0 THEN 'Caution'
            ELSE 'Unsafe'
        END AS safetyStatus
    FROM AggregatedData
)

SELECT *
INTO CosmosOutput
FROM ProcessedData;

SELECT *
INTO BlobOutput
FROM ProcessedData;
