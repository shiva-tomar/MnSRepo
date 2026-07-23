-- Staging model: Flatten E1WBB04 EAN/barcode data using XMLGET
-- Co-authored with CoCo
WITH base AS (
    SELECT
        FILE_NAME,
        docnum,
        matnr,
        article_seq,
        e1wbb03_xml,
        XMLGET(e1wbb03_xml, 'MEINH'):"$"::STRING AS uom
    FROM {{ ref('base_idoc_xml_parsed') }}
)

SELECT
    b.FILE_NAME,
    b.docnum,
    b.matnr,
    b.uom,
    b.article_seq,
    ef.INDEX AS ean_seq,
    XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB04', ef.INDEX), 'EAN11'):"$"::STRING  AS ean_code,
    XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB04', ef.INDEX), 'EANTP'):"$"::STRING  AS ean_type,
    XMLGET(XMLGET(b.e1wbb03_xml, 'E1WBB04', ef.INDEX), 'HPEAN'):"$"::STRING  AS is_main_ean
FROM base b
, LATERAL FLATTEN(INPUT => b.e1wbb03_xml:"E1WBB04") ef
