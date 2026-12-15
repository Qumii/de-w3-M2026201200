-- ===== q4_scd2_versions.sql =====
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

-- ===== q5a_monthly_branch_revenue.sql =====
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

-- ===== q5b_monthly_top3_items.sql =====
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

-- ===== q5c_branch_growth_lag.sql =====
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

-- ===== q5d_never_used_items.sql =====
-- Anti-join: heç bir hadisədə istifadə olunmayan kitablar.
SELECT i.item_id, i.title
FROM dim_item i
LEFT JOIN fact_event f ON f.item_key = i.item_key
WHERE f.event_key IS NULL
ORDER BY i.item_id;

-- ===== q5e_scd1_vs_scd2.sql =====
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

-- ===== q5f_explain_before_after.sql =====
-- 1) Əvvəlcə bu sorğunu indeks yaratmadan EXPLAIN ANALYZE edin və nəticəni saxlayın.
EXPLAIN ANALYZE
SELECT p.branch, d.year_month, COUNT(*) AS event_count, SUM(f.amount) AS revenue
FROM fact_event f
JOIN dim_person_scd2 p ON p.person_key = f.person_key
JOIN dim_date d ON d.date_key = f.date_key
GROUP BY p.branch, d.year_month;

-- 2) İndeksləri yaradın.
CREATE INDEX IF NOT EXISTS idx_fact_person_key ON fact_event(person_key);
CREATE INDEX IF NOT EXISTS idx_fact_date_key ON fact_event(date_key);

-- 3) EYNİ sorğunu yenidən EXPLAIN ANALYZE edin və iki planın faktiki vaxtını müqayisə edin.
EXPLAIN ANALYZE
SELECT p.branch, d.year_month, COUNT(*) AS event_count, SUM(f.amount) AS revenue
FROM fact_event f
JOIN dim_person_scd2 p ON p.person_key = f.person_key
JOIN dim_date d ON d.date_key = f.date_key
GROUP BY p.branch, d.year_month;
