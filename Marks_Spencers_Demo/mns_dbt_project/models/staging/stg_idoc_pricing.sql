-- Staging model: Flatten E1WBB07 pricing conditions using XMLGET
-- Co-authored with CoCo
WITH base AS (
    SELECT
        FILE_NAME,
        docnum,
        matnr,
        locnr,
        currency,
        article_seq,
        e1wbb03_xml
    FROM {{ ref('base_idoc_xml_parsed') }}
)

SELECT
    b.FILE_NAME,
    b.docnum,
    b.matnr,
    b.locnr,
    b.currency,
    b.article_seq,
    pf.INDEX AS price_seq,
    XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'KSCHL'):"$"::STRING       AS condition_type,
    TO_DATE(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'DATAB'):"$"::STRING, 'YYYYMMDD') AS valid_from,
    TO_DATE(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'DATBI'):"$"::STRING, 'YYYYMMDD') AS valid_to,
    XMLGET(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'E1WBB08'), 'VORZN'):"$"::STRING AS sign,
    XMLGET(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'E1WBB08'), 'KWERT'):"$"::FLOAT  AS price_value,
    XMLGET(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'E1WBB08'), 'KPEIN'):"$"::INTEGER AS price_unit,
    XMLGET(XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB07', pf.INDEX), 'E1WBB08'), 'CURCY'):"$"::STRING  AS price_currency
FROM base b
, LATERAL FLATTEN(INPUT => b.e1wbb03_xml:"E1WBB07") pf
