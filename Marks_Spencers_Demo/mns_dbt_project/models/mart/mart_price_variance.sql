-- Mart model: Price variance KPI comparing VKP0 vs ZMR1 markdown by material group and season
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    tags=['daily', 'kpi', 'pricing']
  )
}}

WITH prices_pivoted AS (
    SELECT
        p.material_number,
        p.location_number,
        a.material_group,
        a.season,
        a.season_year,
        MAX(CASE WHEN p.condition_type = 'VKP0' THEN p.price_value END) AS selling_price,
        MAX(CASE WHEN p.condition_type = 'ZMR1' THEN p.price_value END) AS mrp
    FROM {{ ref('mart_article_pricing') }} p
    INNER JOIN {{ ref('mart_article_master') }} a
        ON p.material_number = a.material_number
        AND p.location_number = a.location_number
    WHERE p.is_currently_active = TRUE
    GROUP BY 1, 2, 3, 4, 5
)

SELECT
    material_group,
    season,
    season_year,
    COUNT(*) AS article_count,
    ROUND(AVG(selling_price), 2) AS avg_selling_price,
    ROUND(AVG(mrp), 2) AS avg_mrp,
    ROUND(AVG(mrp - selling_price), 2) AS avg_markdown_amount,
    ROUND(100.0 * AVG(CASE WHEN mrp > 0 THEN (mrp - selling_price) / mrp END), 2) AS avg_markdown_pct,
    ROUND(100.0 * SUM(CASE WHEN selling_price < mrp THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_articles_discounted,
    ROUND(MIN(CASE WHEN mrp > 0 THEN 100.0 * (mrp - selling_price) / mrp END), 2) AS min_markdown_pct,
    ROUND(MAX(CASE WHEN mrp > 0 THEN 100.0 * (mrp - selling_price) / mrp END), 2) AS max_markdown_pct
FROM prices_pivoted
GROUP BY 1, 2, 3
ORDER BY season_year DESC, season, material_group
