-- Staging model: Article master fields extracted from E1WBB01/E1WBB02 XML segments
-- Co-authored with CoCo
SELECT
    FILE_NAME,
    LOADED_AT,
    docnum,
    mandt,
    article_seq,

    -- Article Header (E1WBB01)
    matnr                                                               AS matnr,
    locnr                                                               AS locnr,
    TO_DATE(gltab, 'YYYYMMDD')                                          AS valid_from_date,
    change_indicator,
    language_key,
    currency,
    language_iso,
    sort_field,

    -- Region (ZE1WST01)
    XMLGET(ze1wst01_xml, 'REGIO'):"$"::STRING                           AS region,

    -- Hierarchy (ZE1WBB01)
    XMLGET(ze1wbb01_xml, 'WWGHA'):"$"::STRING                           AS article_group,
    XMLGET(ze1wbb01_xml, 'HIERARCHIE'):"$"::STRING                      AS hierarchy_level,

    -- Material Master (E1WBB02)
    TO_DATE(XMLGET(e1wbb02_xml, 'LAEDA'):"$"::STRING, 'YYYYMMDD')      AS last_changed_date,
    TO_DATE(XMLGET(e1wbb02_xml, 'LIQDT'):"$"::STRING, 'YYYYMMDD')      AS liquidation_date,
    XMLGET(e1wbb02_xml, 'BBTYP'):"$"::STRING                            AS article_type,
    XMLGET(e1wbb02_xml, 'MTART'):"$"::STRING                            AS material_type,
    XMLGET(e1wbb02_xml, 'MATKL'):"$"::STRING                            AS material_group,
    XMLGET(e1wbb02_xml, 'SATNR'):"$"::STRING                            AS variant_of_material,
    XMLGET(e1wbb02_xml, 'BASME'):"$"::STRING                            AS base_uom,
    XMLGET(e1wbb02_xml, 'SAISO'):"$"::STRING                            AS season,
    XMLGET(e1wbb02_xml, 'SAISJ'):"$"::STRING                            AS season_year,
    XMLGET(e1wbb02_xml, 'PRICE_BAND'):"$"::STRING                       AS price_band,
    XMLGET(e1wbb02_xml, 'NTGEW'):"$"::FLOAT                             AS net_weight,

    -- Extended Material Master (ZE1WBB02A)
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'BISMT'):"$"::STRING      AS old_material_number,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'COLOR'):"$"::STRING      AS colour_code,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'SIZE1'):"$"::STRING      AS size_code,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'BRAND_TYPE'):"$"::STRING AS brand_type,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZCLASSID'):"$"::STRING   AS class_id,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZCLASSDESC'):"$"::STRING AS class_desc,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZFAMILY'):"$"::STRING    AS family_code,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZFAMILYDESC'):"$"::STRING AS family_desc,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZSEGMENTDESC'):"$"::STRING AS segment_desc,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'ZMERDESC'):"$"::STRING   AS merchandise_desc,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'SPART'):"$"::STRING      AS division,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'VTXTK'):"$"::STRING      AS short_description,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'BRAND_ID'):"$"::STRING   AS brand_id,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'TRDRANGE'):"$"::STRING   AS trade_range,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'CORE_RANGE'):"$"::STRING AS core_range,
    XMLGET(XMLGET(e1wbb02_xml, 'ZE1WBB02A'), 'BEZEI20'):"$"::STRING    AS description_20,

    -- Sales/Listing (E1WBB09)
    TO_DATE(XMLGET(e1wbb09_xml, 'VKDAB'):"$"::STRING, 'YYYYMMDD')      AS sale_start_date,
    TO_DATE(XMLGET(e1wbb09_xml, 'VKDBI'):"$"::STRING, 'YYYYMMDD')      AS sale_end_date,

    -- Extended Sales (ZE1WBB09)
    XMLGET(XMLGET(e1wbb09_xml, 'ZE1WBB09'), 'UNIT_CASE'):"$"::STRING   AS units_per_case,
    XMLGET(XMLGET(e1wbb09_xml, 'ZE1WBB09'), 'LBL_SIZE'):"$"::STRING    AS label_size,
    XMLGET(XMLGET(e1wbb09_xml, 'ZE1WBB09'), 'ZPOSDESC'):"$"::STRING    AS pos_description,

    -- Description (E1WBB10)
    XMLGET(e1wbb10_xml, 'MAKTM'):"$"::STRING                            AS article_description,

    -- Tax (E1WBB16)
    XMLGET(e1wbb16_xml, 'MWSKZ'):"$"::STRING                            AS tax_code

FROM {{ ref('base_idoc_xml_parsed') }}
