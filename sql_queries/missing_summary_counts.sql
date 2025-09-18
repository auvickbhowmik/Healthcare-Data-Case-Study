WITH ehr AS (
  SELECT
    patient_name,
    provider_name,
    CAST(date_of_service AS DATE) AS dos,
    array_agg(DISTINCT cpt_code ORDER BY cpt_code) AS cpt_list_ehr,
    lower(trim(patient_name)) || '|' || CAST(date_of_service AS DATE)::text || '|' || lower(trim(provider_name)) AS enc_key
  FROM ehr_closed_encounters
  GROUP BY patient_name, provider_name, CAST(date_of_service AS DATE)
),
imported AS (
  SELECT
    patient_name,
    provider_name,
    CAST(from_date_range AS DATE) AS dos,
    array(
      SELECT trim(cpt)
      FROM unnest(string_to_array(trim(both '{}' from cpt_codes), ',')) AS cpt
      ORDER BY cpt
    ) AS cpt_list_imported,
    lower(trim(patient_name)) || '|' || CAST(from_date_range AS DATE)::text || '|' || lower(trim(provider_name)) AS enc_key
  FROM imported_closed_encounters
),
-- Date mismatches
date_mismatch AS (
  SELECT COUNT(*) AS count
  FROM (
    SELECT e.enc_key, e.dos AS ehr_dos, i.dos AS imported_dos,
           ROW_NUMBER() OVER (
             PARTITION BY e.enc_key
             ORDER BY abs(e.dos - i.dos)
           ) AS rn
    FROM ehr e
    INNER JOIN imported i
      ON lower(trim(e.patient_name)) = lower(trim(i.patient_name))
     AND lower(trim(e.provider_name)) = lower(trim(i.provider_name))
  ) t
  WHERE rn = 1 AND ehr_dos <> imported_dos
),
-- CPT mismatches
cpt_mismatch AS (
  SELECT COUNT(*) AS count
  FROM ehr e
  INNER JOIN imported i
    ON e.enc_key = i.enc_key
  WHERE e.cpt_list_ehr IS DISTINCT FROM i.cpt_list_imported
),
-- Fully missing
fully_missing AS (
  SELECT COUNT(*) AS count
  FROM ehr e
  LEFT JOIN imported i
    ON e.enc_key = i.enc_key
  WHERE i.enc_key IS NULL
),
-- Total discrepancies
total_discrepancies AS (
  SELECT (SELECT count FROM date_mismatch) 
       + (SELECT count FROM cpt_mismatch) 
       + (SELECT count FROM fully_missing) AS total
)
SELECT '1' AS query,
       'Date Mismatches' AS description,
       date_mismatch.count AS count,
       ROUND((date_mismatch.count::decimal / total_discrepancies.total) * 100, 2) AS percent_of_total
FROM date_mismatch, total_discrepancies
UNION ALL
SELECT '2',
       'CPT Mismatches',
       cpt_mismatch.count,
       ROUND((cpt_mismatch.count::decimal / total_discrepancies.total) * 100, 2)
FROM cpt_mismatch, total_discrepancies
UNION ALL
SELECT '3',
       'Fully Missing',
       fully_missing.count,
       ROUND((fully_missing.count::decimal / total_discrepancies.total) * 100, 2)
FROM fully_missing, total_discrepancies;
