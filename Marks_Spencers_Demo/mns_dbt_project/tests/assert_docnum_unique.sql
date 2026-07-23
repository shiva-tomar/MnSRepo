SELECT docnum, COUNT(*) AS cnt
FROM {{ ref('stg_idoc_header') }}
GROUP BY 1
HAVING cnt > 1