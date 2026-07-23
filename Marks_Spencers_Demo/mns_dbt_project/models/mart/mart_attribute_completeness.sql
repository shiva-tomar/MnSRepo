-- Mart model: E-commerce attribute completeness scoring by material group and season
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    tags=['daily', 'kpi', 'ecommerce']
  )
}}

WITH ecom_attributes AS (
    SELECT
        a.docnum,
        a.matnr,
        a.locnr,
        a.article_seq,
        a.attribute_name,
        a.attribute_value_text
    FROM {{ ref('stg_idoc_attributes') }} a
    WHERE a.attribute_name IN (
        'CAA26737',   -- MATERIAL ECOM
        'CAA26145',   -- FASTENING ECOM
        'CAA17479',   -- PATTERN TYPE ECOM
        'CAA26252',   -- FIT ECOM
        'CAA26151',   -- PRODUCT SHAPE ECOM
        'CAA17478',   -- SLEEVE LENGTH ECOM
        'CAA26738',   -- NECK SHAPE ECOM
        'CAA26734',   -- COLLAR TYPE ECOM
        'CAA24588',   -- PRODUCT LENGTHS ECOM
        'CAA26085',   -- LINED UNLINED ECOM
        'CAA30486'    -- FINALISE FOR WEBSITE CUSTOMER
    )
),

articles AS (
    SELECT
        material_number,
        location_number,
        material_group,
        season,
        season_year,
        docnum
    FROM {{ ref('mart_article_master') }}
),

completeness AS (
    SELECT
        art.material_number,
        art.location_number,
        art.material_group,
        art.season,
        art.season_year,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26737' THEN ea.attribute_name END) AS has_material,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26145' THEN ea.attribute_name END) AS has_fastening,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA17479' THEN ea.attribute_name END) AS has_pattern_type,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26252' THEN ea.attribute_name END) AS has_fit,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26151' THEN ea.attribute_name END) AS has_product_shape,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA17478' THEN ea.attribute_name END) AS has_sleeve_length,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26738' THEN ea.attribute_name END) AS has_neck_shape,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26734' THEN ea.attribute_name END) AS has_collar_type,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA24588' THEN ea.attribute_name END) AS has_product_length,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA26085' THEN ea.attribute_name END) AS has_lined_unlined,
        COUNT(DISTINCT CASE WHEN ea.attribute_name = 'CAA30486' THEN ea.attribute_name END) AS has_website_finalised
    FROM articles art
    LEFT JOIN ecom_attributes ea
        ON art.material_number = ea.matnr
        AND art.location_number = ea.locnr
        AND art.docnum = ea.docnum
    GROUP BY 1, 2, 3, 4, 5
)

SELECT
    material_group,
    season,
    season_year,
    COUNT(*) AS article_count,
    ROUND(100.0 * SUM(has_material) / COUNT(*), 1) AS pct_material,
    ROUND(100.0 * SUM(has_fastening) / COUNT(*), 1) AS pct_fastening,
    ROUND(100.0 * SUM(has_pattern_type) / COUNT(*), 1) AS pct_pattern_type,
    ROUND(100.0 * SUM(has_fit) / COUNT(*), 1) AS pct_fit,
    ROUND(100.0 * SUM(has_product_shape) / COUNT(*), 1) AS pct_product_shape,
    ROUND(100.0 * SUM(has_sleeve_length) / COUNT(*), 1) AS pct_sleeve_length,
    ROUND(100.0 * SUM(has_neck_shape) / COUNT(*), 1) AS pct_neck_shape,
    ROUND(100.0 * SUM(has_collar_type) / COUNT(*), 1) AS pct_collar_type,
    ROUND(100.0 * SUM(has_product_length) / COUNT(*), 1) AS pct_product_length,
    ROUND(100.0 * SUM(has_lined_unlined) / COUNT(*), 1) AS pct_lined_unlined,
    ROUND(100.0 * SUM(has_website_finalised) / COUNT(*), 1) AS pct_website_finalised,
    ROUND(100.0 * (
        SUM(has_material) + SUM(has_fastening) + SUM(has_pattern_type) +
        SUM(has_fit) + SUM(has_product_shape) + SUM(has_sleeve_length) +
        SUM(has_neck_shape) + SUM(has_collar_type) + SUM(has_product_length) +
        SUM(has_lined_unlined) + SUM(has_website_finalised)
    ) / (COUNT(*) * 11.0), 1) AS overall_completeness_pct
FROM completeness
GROUP BY 1, 2, 3
ORDER BY season_year DESC, article_count DESC
