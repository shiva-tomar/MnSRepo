-- Mart model: EAN barcode coverage and gap analysis by material group and season
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    tags=['daily', 'kpi', 'operational']
  )
}}

WITH article_eans AS (
    SELECT
        m.material_number,
        m.location_number,
        m.material_group,
        m.season,
        m.season_year,
        m.primary_ean,
        m.all_eans,
        CASE WHEN m.primary_ean IS NOT NULL THEN 1 ELSE 0 END AS has_primary_ean,
        CASE WHEN m.all_eans IS NOT NULL THEN 1 ELSE 0 END AS has_any_ean,
        COALESCE(ARRAY_SIZE(SPLIT(m.all_eans, '|')), 0) AS ean_count
    FROM {{ ref('mart_article_master') }} m
)

SELECT
    material_group,
    season,
    season_year,
    COUNT(*) AS article_count,
    SUM(has_any_ean) AS articles_with_ean,
    SUM(has_primary_ean) AS articles_with_primary_ean,
    COUNT(*) - SUM(has_any_ean) AS articles_missing_ean,
    ROUND(100.0 * SUM(has_any_ean) / COUNT(*), 1) AS pct_ean_coverage,
    ROUND(100.0 * SUM(has_primary_ean) / COUNT(*), 1) AS pct_primary_ean_coverage,
    ROUND(AVG(ean_count), 2) AS avg_eans_per_article,
    MAX(ean_count) AS max_eans_per_article,
    SUM(CASE WHEN has_any_ean = 1 AND has_primary_ean = 0 THEN 1 ELSE 0 END) AS has_ean_but_no_primary
FROM article_eans
GROUP BY 1, 2, 3
ORDER BY season_year DESC, articles_missing_ean DESC
