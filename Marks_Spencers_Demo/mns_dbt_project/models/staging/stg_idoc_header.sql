-- Staging model: IDoc EDI_DC40 header fields from base XML parsed model
-- Co-authored with CoCo
SELECT DISTINCT
    FILE_NAME,
    LOADED_AT,
    docnum,
    mandt,
    docrel,
    status,
    idoctyp,
    cimtyp,
    mestyp,
    sender_port,
    sender_partner,
    receiver_port,
    receiver_partner,
    TO_DATE(header_credat, 'YYYYMMDD')  AS created_date,
    header_cretim                        AS created_time,
    serial_number
FROM {{ ref('base_idoc_xml_parsed') }}
