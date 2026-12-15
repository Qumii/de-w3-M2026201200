# Həftə 3 — Ulduz sxemi və analitik SQL

**Tələbə ID:** M2026201200  
**Domen:** Kitabxana

## Quraşdırma
Python 3.10+ tövsiyə olunur.

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install pandas sqlalchemy duckdb duckdb-engine
```

## İşə salma
Layihə qovluğunda:

```bash
python load_w3.py M2026201200
```

Skript `week3_M2026201200.duckdb` bazasını yaradır və cədvəl saylarını çap edir. Dataset `data/` qovluğundadır. SQL sorğularını DuckDB mühitində həmin bazaya qoşularaq `queries/` qovluğundan bir-bir icra edin.

## Fayl strukturu
- `schema.sql` — DDL və məhdudiyyətlər
- `load_w3.py` — CSV yüklənməsi, SCD2, gəlir hesablanması və lokal injection nümayişi
- `queries/` — tapşırığın SQL sorğuları
- `data/` — tələbə ID-sinə uyğun dörd CSV
- `REPORT.md` — hesabat
- `DECISIONS.md` — dizayn qərarları
- `AI_USAGE.md` — AI istifadəsinin açıqlanması
- `star_schema.mmd` — sxemin Mermaid təsviri

## Vacib qeydlər
1. Generatoru ayrıca yenidən işə salmaq istəsəniz: `python gen_w3.py 2026201200`.
2. Generatorun yaratdığı fayllar layihədəki `data/` qovluğuna köçürülməlidir; hazır CSV-lər artıq oradadır.
3. Ekran görüntülərində `whoami`, `date` və ID görünməlidir. Windows PowerShell-də `whoami` və `Get-Date -Format 'yyyy-MM-dd HH:mm:ss'` işlədin; sonra ID-ni çap edin: `Write-Output 'M2026201200'`.
4. `EXPLAIN ANALYZE` nəticələrini indeksdən əvvəl və sonra ayrıca saxlayın.
5. Kağız üzərində ulduz sxemini özünüz çəkin; ad, ID və tarixi əl yazısı ilə qeyd edin.
6. Git tarixçəsində ən azı 6 mənalı commit yaradın.
