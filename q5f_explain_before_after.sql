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
