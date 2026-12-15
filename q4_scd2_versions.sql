-- Ən çox dəyişiklik/versiyası olan şəxsin bütün SCD2 versiyaları.
WITH person_versions AS (
    SELECT person_id, COUNT(*) AS version_count
    FROM dim_person_scd2
    GROUP BY person_id
), most_changed AS (
    SELECT person_id
    FROM person_versions
    ORDER BY version_count DESC, person_id
    LIMIT 1
)
SELECT d.*
FROM dim_person_scd2 d
JOIN most_changed m USING (person_id)
ORDER BY d.valid_from;
