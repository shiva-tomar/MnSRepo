-- Staging model: Flatten ZE1WBB01A article attributes using XMLGET
-- Co-authored with CoCo
WITH base AS (
    SELECT
        FILE_NAME,
        docnum,
        matnr,
        locnr,
        article_seq,
        article_xml
    FROM {{ ref('base_idoc_xml_parsed') }}
)

SELECT
    b.FILE_NAME,
    b.docnum,
    b.matnr,
    b.locnr,
    b.article_seq,
    af.INDEX AS attr_seq,
    XMLGET(XMLGET(b.article_xml, 'ZE1WBB01A', af.INDEX), 'ATNAM'):"$"::STRING  AS attribute_name,
    XMLGET(XMLGET(b.article_xml, 'ZE1WBB01A', af.INDEX), 'ATBEZ'):"$"::STRING  AS attribute_label,
    XMLGET(XMLGET(b.article_xml, 'ZE1WBB01A', af.INDEX), 'ATWRT'):"$"::STRING  AS attribute_value_code,
    XMLGET(XMLGET(b.article_xml, 'ZE1WBB01A', af.INDEX), 'ATWTB'):"$"::STRING  AS attribute_value_text
FROM base b
, LATERAL FLATTEN(INPUT => b.article_xml:"ZE1WBB01A") af
