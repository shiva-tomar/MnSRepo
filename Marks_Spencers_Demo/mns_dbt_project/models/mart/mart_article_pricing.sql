-- Mart model: Article pricing conditions with validity periods from SAP IDoc data
-- Co-authored with CoCo
{{
  config(
    materialized='table',
    cluster_by=['location_number', 'valid_from'],
    tags=['daily', 'pricing']
  )
}}

SELECT
    p.docnum,
    p.matnr                    AS material_number,
    p.locnr                    AS location_number,
    p.currency,
    p.condition_type,
    p.valid_from,
    p.valid_to,
    p.price_value,
    p.price_unit,
    p.price_currency,
    p.sign,
    CURRENT_DATE BETWEEN p.valid_from AND p.valid_to AS is_currently_active
FROM {{ ref('stg_idoc_pricing') }} p
