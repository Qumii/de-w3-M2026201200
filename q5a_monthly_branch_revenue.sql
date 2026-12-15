-- Filial üzrə aylıq hadisə sayı və gəlir (CTE).
WITH monthly AS (
    SELECT p.branch, d.year_month,
           COUNT(*) AS event_count,
           SUM(f.amount) AS revenue
    FROM fact_event f
    JOIN dim_person_scd2 p ON p.person_key = f.person_key
    JOIN dim_date d ON d.date_key = f.date_key
    GROUP BY p.branch, d.year_month
)
SELECT branch, year_month, event_count, ROUND(revenue, 2) AS revenue
FROM monthly
ORDER BY branch, year_month;
