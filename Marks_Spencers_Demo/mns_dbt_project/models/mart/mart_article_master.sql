-- Mart model: Article Master combining IDoc header, article, EAN, and attribute data
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    cluster_by=['location_number', 'valid_from_date'],
    tags=['daily', 'article_master']
  )
}}

WITH combined AS (
    SELECT * FROM {{ ref('int_article_combined') }}
),

headers AS (
    SELECT * FROM {{ ref('stg_idoc_header') }}
),

eans AS (
    SELECT
        matnr,
        docnum,
        MAX(CASE WHEN is_main_ean = 'X' THEN ean_code END) AS primary_ean,
        LISTAGG(ean_code, '|') WITHIN GROUP (ORDER BY ean_seq) AS all_eans
    FROM {{ ref('stg_idoc_ean') }}
    GROUP BY 1, 2
)

SELECT
    -- IDoc metadata
    c.docnum,
    h.created_date,
    h.sender_partner,
    c.FILE_NAME AS source_file,

    -- Article identity
    c.matnr                         AS material_number,
    c.locnr                         AS location_number,
    c.article_description,
    c.short_description,
    c.pos_description,

    -- Classification
    c.material_type,
    c.material_group,
    c.article_type,
    c.hierarchy_level,
    c.article_group,
    c.division,
    c.brand_id,
    c.brand_type,
    c.class_id,
    c.class_desc,
    c.family_code,
    c.family_desc,
    c.segment_desc,
    c.merchandise_desc,

    -- Product attributes
    c.colour,
    c.gender,
    c.sleeve_length,
    c.pattern_type,
    c.material_ecom,
    c.fastening,
    c.colour_code,
    c.size_code,

    -- Season & range
    c.season,
    c.season_year,
    c.season_launch,
    c.trade_range,
    c.core_range,
    c.plan_a2_rawmat,

    -- Dates
    c.valid_from_date,
    c.sale_start_date,
    c.sale_end_date,
    c.last_changed_date,
    c.liquidation_date,

    -- Pricing & currency
    c.currency,
    c.price_band,
    c.tax_code,

    -- Physical
    c.base_uom,
    c.uom,
    c.net_weight,
    c.gross_weight,
    c.weight_unit,
    c.length,
    c.width,
    c.height,

    -- Barcodes
    e.primary_ean,
    e.all_eans,

    -- Geography
    c.region,
    c.language_iso,

    -- Audit
    c.LOADED_AT                      AS dbt_loaded_at,
    CURRENT_TIMESTAMP()              AS dbt_updated_at

FROM combined c
LEFT JOIN headers h ON c.docnum = h.docnum
LEFT JOIN eans e   ON c.matnr  = e.matnr AND c.docnum = e.docnum
