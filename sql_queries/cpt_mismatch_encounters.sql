WITH ehr AS (
  SELECT
    patient_name,
    provider_name,
    CAST(date_of_service AS DATE) AS dos,
    array_agg(DISTINCT cpt_code ORDER BY cpt_code) AS cpt_list_ehr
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
    ) AS cpt_list_imported
  FROM imported_closed_encounters
)
SELECT
  e.patient_name,
  e.provider_name,
  e.dos,
  e.cpt_list_ehr,
  i.cpt_list_imported
FROM ehr e
INNER JOIN imported i
  ON lower(trim(e.patient_name)) = lower(trim(i.patient_name))
 AND lower(trim(e.provider_name)) = lower(trim(i.provider_name))
 AND e.dos = i.dos
WHERE e.cpt_list_ehr IS DISTINCT FROM i.cpt_list_imported
ORDER BY e.dos DESC;
