SELECT
  e."Provider Name" AS provider_name,
  COUNT(*) AS missing_count
FROM
  (
    SELECT
      patient_name AS "Patient Name",
      provider_name AS "Provider Name",
      date_of_service AS "Date of Service",
      array_agg (DISTINCT cpt_code) AS cpt_list_ehr,
      LOWER(patient_name) || '|' || to_char (date_of_service, 'YYYY-MM-DD') || '|' || LOWER(provider_name) AS enc_key
    FROM
      ehr_closed_encounters
    GROUP BY
      patient_name,
      provider_name,
      date_of_service
  ) e
  LEFT JOIN (
    SELECT
      LOWER(patient_name) || '|' || to_char (
        from_date_range, -- Removed to_date function
        'YYYY-MM-DD'
      ) || '|' || LOWER(provider_name) AS enc_key
    FROM
      imported_closed_encounters
  ) i ON e.enc_key = i.enc_key
WHERE
  i.enc_key IS NULL
GROUP BY
  e."Provider Name"
ORDER BY
  missing_count DESC;