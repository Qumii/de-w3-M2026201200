-- SCD2: hadisə tarixində qüvvədə olan filial.
WITH scd2 AS (
    SELECT p.branch, SUM(f.amount) AS revenue_scd2
    FROM fact_event f
    JOIN dim_person_scd2 p ON p.person_key = f.person_key
    GROUP BY p.branch
),
-- SCD1: şəxsin hazırkı filialı bütün keçmiş hadisələrə tətbiq olunur.
scd1 AS (
    SELECT current_p.branch, SUM(f.amount) AS revenue_scd1
    FROM fact_event f
    JOIN dim_person_scd2 event_p ON event_p.person_key = f.person_key
    JOIN dim_person_scd2 current_p
      ON current_p.person_id = event_p.person_id AND current_p.is_current = TRUE
    GROUP BY current_p.branch
)
SELECT COALESCE(a.branch, b.branch) AS branch,
       ROUND(COALESCE(a.revenue_scd2, 0), 2) AS revenue_scd2,
       ROUND(COALESCE(b.revenue_scd1, 0), 2) AS revenue_scd1,
       ROUND(COALESCE(b.revenue_scd1, 0) - COALESCE(a.revenue_scd2, 0), 2) AS difference
FROM scd2 a
FULL OUTER JOIN scd1 b ON a.branch = b.branch
ORDER BY branch;
