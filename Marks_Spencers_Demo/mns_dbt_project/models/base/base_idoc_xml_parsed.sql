-- Base model: Parse SAP IDoc XML into one row per article with XMLGET extraction
-- Co-authored with CoCo
{{
  config(
    materialized='ephemeral'
  )
}}

WITH raw AS (
    SELECT FILE_NAME, LOADED_AT, XML_CONTENT
    FROM {{ source('raw', 'WBBDLD06_RAW') }}
),

flattened AS (
    SELECT
        r.FILE_NAME,
        r.LOADED_AT,
        r.XML_CONTENT,
        f.INDEX AS article_seq,
        XMLGET(r.XML_CONTENT, 'E1WBB01', f.INDEX) AS article_xml
    FROM raw r
    , LATERAL FLATTEN(INPUT => r.XML_CONTENT:"E1WBB01") f
)

SELECT
    FILE_NAME,
    LOADED_AT,
    XML_CONTENT,
    article_seq,
    article_xml,

    -- IDoc header (EDI_DC40)
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'DOCNUM'):"$"::STRING   AS docnum,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'MANDT'):"$"::STRING    AS mandt,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'DOCREL'):"$"::STRING   AS docrel,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'STATUS'):"$"::STRING   AS status,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'IDOCTYP'):"$"::STRING  AS idoctyp,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'CIMTYP'):"$"::STRING   AS cimtyp,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'MESTYP'):"$"::STRING   AS mestyp,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'SNDPOR'):"$"::STRING   AS sender_port,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'SNDPRN'):"$"::STRING   AS sender_partner,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'RCVPOR'):"$"::STRING   AS receiver_port,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'RCVPRN'):"$"::STRING   AS receiver_partner,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'CREDAT'):"$"::STRING   AS header_credat,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'CRETIM'):"$"::STRING   AS header_cretim,
    XMLGET(XMLGET(XML_CONTENT, 'EDI_DC40'), 'SERIAL'):"$"::STRING   AS serial_number,

    -- Article header fields (E1WBB01)
    XMLGET(article_xml, 'MATNR'):"$"::STRING    AS matnr,
    XMLGET(article_xml, 'LOCNR'):"$"::STRING    AS locnr,
    XMLGET(article_xml, 'GLTAB'):"$"::STRING    AS gltab,
    XMLGET(article_xml, 'AENKZ'):"$"::STRING    AS change_indicator,
    XMLGET(article_xml, 'SPRAS'):"$"::STRING    AS language_key,
    XMLGET(article_xml, 'WAERS'):"$"::STRING    AS currency,
    XMLGET(article_xml, 'LANG_ISO'):"$"::STRING AS language_iso,
    XMLGET(article_xml, 'BSORT'):"$"::STRING    AS sort_field,

    -- Nested XML elements (exposed for downstream XMLGET access)
    XMLGET(article_xml, 'E1WBB02')   AS e1wbb02_xml,
    XMLGET(article_xml, 'E1WBB03')   AS e1wbb03_xml,
    XMLGET(article_xml, 'E1WBB09')   AS e1wbb09_xml,
    XMLGET(article_xml, 'E1WBB10')   AS e1wbb10_xml,
    XMLGET(article_xml, 'E1WBB16')   AS e1wbb16_xml,
    XMLGET(article_xml, 'ZE1WST01')  AS ze1wst01_xml,
    XMLGET(article_xml, 'ZE1WBB01')  AS ze1wbb01_xml

FROM flattened
