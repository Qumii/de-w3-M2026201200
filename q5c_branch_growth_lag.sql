-- Filial üzrə aylıq gəlir artımı; ilk ay üçün əvvəlki ay olmadığından NULL qaytarılır.
WITH monthly AS (
    SELECT p.branch, d.year_month, SUM(f.amount) AS revenue
    FROM fact_event f
    JOIN dim_person_scd2 p ON p.person_key = f.person_key
    JOIN dim_date d ON d.date_key = f.date_key
    GROUP BY p.branch, d.year_month
), compared AS (
    SELECT branch, year_month, revenue,
           LAG(revenue) OVER (PARTITION BY branch ORDER BY year_month) AS previous_revenue
    FROM monthly
)
SELECT branch, year_month, ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - previous_revenue) / NULLIF(previous_revenue, 0), 2) AS growth_pct
FROM compared
ORDER BY branch, year_month;
