-- EHR encounter-level view
SELECT
  patient_name AS patient_name,
  provider_name AS provider_name,
  date_of_service::date AS dos,
  array_agg(DISTINCT cpt_code ORDER BY cpt_code) AS cpt_list_ehr,
  lower(patient_name) || '|' || date_of_service::text || '|' || lower(provider_name) AS enc_key
FROM ehr_closed_encounters
GROUP BY patient_name, provider_name, date_of_service;