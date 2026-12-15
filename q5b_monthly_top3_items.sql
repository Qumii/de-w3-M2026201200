-- DENSE_RANK: eyni istifadəyə malik kitablar eyni yeri tutur.
-- Buna görə nəticədə bərabərlik olduqda 3-dən çox kitab görünə bilər.
WITH item_month AS (
    SELECT d.year_month, i.item_id, i.title,
           COUNT(*) AS event_count,
           SUM(f.quantity) AS total_quantity
    FROM fact_event f
    JOIN dim_item i ON i.item_key = f.item_key
    JOIN dim_date d ON d.date_key = f.date_key
    GROUP BY d.year_month, i.item_id, i.title
)
SELECT *
FROM item_month
QUALIFY DENSE_RANK() OVER (PARTITION BY year_month ORDER BY event_count DESC) <= 3
ORDER BY year_month, event_count DESC, item_id;
