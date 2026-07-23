-- Staging model: Extract E1WBB03 dimension and weight data using XMLGET
-- Co-authored with CoCo
SELECT
    FILE_NAME,
    docnum,
    matnr,
    XMLGET(e1wbb03_xml, 'MEINH'):"$"::STRING   AS uom,
    XMLGET(e1wbb03_xml, 'UMREZ'):"$"::FLOAT     AS uom_numerator,
    XMLGET(e1wbb03_xml, 'UMREN'):"$"::FLOAT     AS uom_denominator,
    XMLGET(e1wbb03_xml, 'LAENG'):"$"::FLOAT     AS length,
    XMLGET(e1wbb03_xml, 'BREIT'):"$"::FLOAT     AS width,
    XMLGET(e1wbb03_xml, 'HOEHE'):"$"::FLOAT     AS height,
    XMLGET(e1wbb03_xml, 'VOLUM'):"$"::FLOAT     AS volume,
    XMLGET(e1wbb03_xml, 'BRGEW'):"$"::FLOAT     AS gross_weight,
    XMLGET(e1wbb03_xml, 'GEWEI'):"$"::STRING     AS weight_unit
FROM {{ ref('base_idoc_xml_parsed') }}
