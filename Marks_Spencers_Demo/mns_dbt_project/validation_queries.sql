-- Validation queries for SAP IDoc dbt models
-- Co-authored with CoCo
SELECT COUNT(*) AS idoc_count FROM SAP_IDOC_DB.RAW.WBBDLD06_RAW;

-- How many articles total across all IDocs?
SELECT COUNT(*) AS article_count FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_MASTER;

-- Top materials by location
SELECT location_number, COUNT(DISTINCT material_number) AS skus
FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_MASTER
GROUP BY location_number ORDER BY skus DESC;

-- Current active prices
SELECT material_number, location_number, condition_type, price_value, currency
FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_PRICING
WHERE is_currently_active = TRUE
ORDER BY material_number;

-- Attribute distribution (e.g. gender breakdown)
SELECT attribute_value_text AS gender, COUNT(*) AS cnt
FROM SAP_IDOC_DB.STAGING_STAGING.STG_IDOC_ATTRIBUTES
WHERE attribute_name = 'CAA17498'
GROUP BY 1 ORDER BY 2 DESC;