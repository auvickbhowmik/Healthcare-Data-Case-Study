SELECT 
  e.patient_name,
  e.provider_name,
  e.dos,
  e.cpt_list_ehr
FROM (
  SELECT
    patient_name,
    provider_name,
    CAST(date_of_service AS DATE) AS dos,
    array_agg(DISTINCT cpt_code ORDER BY cpt_code) AS cpt_list_ehr,
    lower(trim(patient_name)) || '|' || CAST(date_of_service AS DATE)::text || '|' || lower(trim(provider_name)) AS enc_key
  FROM ehr_closed_encounters
  GROUP BY patient_name, provider_name, CAST(date_of_service AS DATE)
) e
LEFT JOIN (
  SELECT
    patient_name,
    provider_name,
    CAST(from_date_range AS DATE) AS dos,
    string_to_array(trim(both '{}' from cpt_codes), ',') AS cpt_list_imported,
    lower(trim(patient_name)) || '|' || CAST(from_date_range AS DATE)::text || '|' || lower(trim(provider_name)) AS enc_key
  FROM imported_closed_encounters
) i ON e.enc_key = i.enc_key
WHERE i.enc_key IS NULL
ORDER BY e.dos DESC;
