-- Mart model: Assortment breadth KPI tracking SKU, colour, and size diversity by material group and season
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    tags=['daily', 'kpi', 'assortment']
  )
}}

SELECT
    material_group,
    season,
    season_year,
    COUNT(DISTINCT material_number) AS distinct_skus,
    COUNT(DISTINCT colour) AS distinct_colours,
    COUNT(DISTINCT size_code) AS distinct_sizes,
    COUNT(DISTINCT colour_code) AS distinct_colour_codes,
    COUNT(DISTINCT brand_id) AS distinct_brands,
    COUNT(DISTINCT division) AS distinct_divisions,
    ROUND(COUNT(DISTINCT colour)::FLOAT / NULLIF(COUNT(DISTINCT material_number), 0), 2) AS colours_per_sku,
    ROUND(COUNT(DISTINCT size_code)::FLOAT / NULLIF(COUNT(DISTINCT material_number), 0), 2) AS sizes_per_sku,
    COUNT(DISTINCT CASE WHEN season_year = '2026' THEN material_number END) AS new_season_skus,
    COUNT(DISTINCT CASE WHEN season_year != '2026' THEN material_number END) AS carryover_skus,
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN season_year = '2026' THEN material_number END) 
        / NULLIF(COUNT(DISTINCT material_number), 0), 1) AS pct_new_season
FROM {{ ref('mart_article_master') }}
GROUP BY 1, 2, 3
ORDER BY season_year DESC, distinct_skus DESC
