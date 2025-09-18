-- Imported encounter-level view
SELECT
  patient_name AS patient_name,
  provider_name AS provider_name,
  from_date_range::date AS dos,
  string_to_array(trim(both '{}' from cpt_codes), ',') AS cpt_list_imported,
  lower(patient_name) || '|' || from_date_range::date::text || '|' || lower(provider_name) AS enc_key
FROM imported_closed_encounters;