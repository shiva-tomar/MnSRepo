WITH articles AS (
    SELECT * FROM {{ ref('stg_idoc_article') }}
),

-- Pivot most-used classification attributes
attrs_pivoted AS (
    SELECT
        docnum,
        matnr,
        locnr,
        article_seq,
        MAX(CASE WHEN attribute_name = 'ZCOLOUR'  THEN attribute_value_text END) AS colour,
        MAX(CASE WHEN attribute_name = 'CAA17498'  THEN attribute_value_text END) AS gender,
        MAX(CASE WHEN attribute_name = 'CAA17478'  THEN attribute_value_text END) AS sleeve_length,
        MAX(CASE WHEN attribute_name = 'CAA17479'  THEN attribute_value_text END) AS pattern_type,
        MAX(CASE WHEN attribute_name = 'CAA26737'  THEN attribute_value_text END) AS material_ecom,
        MAX(CASE WHEN attribute_name = 'CAA26145'  THEN attribute_value_text END) AS fastening,
        MAX(CASE WHEN attribute_name = 'CAA24752'  THEN attribute_value_text END) AS season_launch,
        MAX(CASE WHEN attribute_name = 'CAA26495'  THEN attribute_value_text END) AS plan_a2_rawmat
    FROM {{ ref('stg_idoc_attributes') }}
    GROUP BY 1, 2, 3, 4
),

dims AS (
    SELECT * FROM {{ ref('stg_idoc_dimensions') }}
)

SELECT
    a.*,
    ap.colour,
    ap.gender,
    ap.sleeve_length,
    ap.pattern_type,
    ap.material_ecom,
    ap.fastening,
    ap.season_launch,
    ap.plan_a2_rawmat,
    d.uom,
    d.length,
    d.width,
    d.height,
    d.gross_weight,
    d.weight_unit
FROM articles a
LEFT JOIN attrs_pivoted ap
    ON a.docnum = ap.docnum AND a.matnr = ap.matnr AND a.locnr = ap.locnr AND a.article_seq = ap.article_seq
LEFT JOIN dims d
    ON a.docnum = d.docnum AND a.matnr = d.matnr
