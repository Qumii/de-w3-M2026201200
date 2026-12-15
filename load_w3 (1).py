"""Fərdi kitabxana datasetini DuckDB-yə yükləyir.
İşə salma: python load_w3.py M2026201200
Quraşdırma: pip install pandas sqlalchemy duckdb duckdb-engine
"""
from pathlib import Path
from datetime import date
import sys
import pandas as pd
from sqlalchemy import create_engine, text

STUDENT_ID = sys.argv[1] if len(sys.argv) > 1 else "M2026201200"
if STUDENT_ID != "M2026201200":
    raise SystemExit("Bu hazırlanmış dataset M2026201200 ID-si üçündür.")
ROOT = Path(__file__).resolve().parent
DATA = ROOT / "data"
DB_PATH = ROOT / f"week3_{STUDENT_ID}.duckdb"
if DB_PATH.exists():
    DB_PATH.unlink()  # skript təkrar başladıldıqda təmiz bazadan başlasın
engine = create_engine(f"duckdb:///{DB_PATH}")

people = pd.read_csv(DATA / f"kitabxana_people_{STUDENT_ID[1:]}.csv")
items = pd.read_csv(DATA / f"kitabxana_items_{STUDENT_ID[1:]}.csv")
events = pd.read_csv(DATA / f"kitabxana_events_{STUDENT_ID[1:]}.csv", parse_dates=["event_date"])
changes = pd.read_csv(DATA / f"kitabxana_changes_{STUDENT_ID[1:]}.csv", parse_dates=["changed_at"])

# Generatorun verdiyi sütunları yoxla; fərqli dataset səssiz qəbul edilmir.
assert list(people.columns) == ["person_id", "name", "branch", "plan"]
assert list(items.columns) == ["item_id", "title", "category", "price"]
assert list(events.columns) == ["event_id", "person_id", "item_id", "branch", "event_date", "quantity"]
assert list(changes.columns) == ["person_id", "new_branch", "new_plan", "changed_at"]

with engine.begin() as conn:
    ddl = (ROOT / "schema.sql").read_text(encoding="utf-8")
    for statement in ddl.split(";"):
        if statement.strip():
            conn.execute(text(statement))

    # Tarix ölçüsü: generatorun hadisə tarixlərinin minimumundan maksimumuna qədər.
    date_range = pd.date_range(events.event_date.min().normalize(), events.event_date.max().normalize(), freq="D")
    dates = pd.DataFrame({
        "date_key": date_range.strftime("%Y%m%d").astype(int),
        "full_date": date_range.date,
        "year": date_range.year,
        "month": date_range.month,
        "day": date_range.day,
        "weekday": (date_range.dayofweek + 1) % 7,  # 0 bazar günü
        "year_month": date_range.strftime("%Y-%m")
    })
    dates.to_sql("dim_date", conn, if_exists="append", index=False)

    # Kitab ölçüsü: qiymət də saxlanılır, çünki gəlir = qiymət * miqdar.
    item_dim = items.copy()
    item_dim.insert(0, "item_key", range(1, len(item_dim) + 1))
    item_dim[["item_key", "item_id", "title", "category", "price"]].to_sql(
        "dim_item", conn, if_exists="append", index=False)

    # SCD Type 2: filial və ya plan dəyişdikdə yeni versiya açılır.
    start_date = events.event_date.min().normalize().date()
    version_rows = []
    person_key = 1
    for p in people.itertuples(index=False):
        person_changes = changes.loc[changes.person_id == p.person_id].sort_values("changed_at")
        versions = [(start_date, p.branch, p.plan)]
        for ch in person_changes.itertuples(index=False):
            versions.append((ch.changed_at.date(), ch.new_branch, ch.new_plan))
        # Hər versiyanın bitmə tarixi növbəti versiyanın başlama tarixidir (exclusive).
        for idx, (valid_from, branch, plan) in enumerate(versions):
            valid_to = versions[idx + 1][0] if idx + 1 < len(versions) else date(9999, 12, 31)
            if valid_from >= valid_to:
                raise ValueError(f"SCD tarixləri düzgün deyil: person_id={p.person_id}")
            version_rows.append((person_key, p.person_id, p.name, branch, plan,
                                 valid_from, valid_to, idx == len(versions) - 1))
            person_key += 1
    person_dim = pd.DataFrame(version_rows, columns=[
        "person_key", "person_id", "name", "branch", "plan", "valid_from", "valid_to", "is_current"])
    person_dim.to_sql("dim_person_scd2", conn, if_exists="append", index=False)

    # Hadisənin tarixinə uyğun SCD2 versiyasını və kitabın qiymətini tapırıq.
    event_stage = events.merge(items[["item_id", "price"]], on="item_id", how="left", validate="many_to_one")
    event_stage["amount"] = (event_stage["price"] * event_stage["quantity"]).round(2)
    event_stage["date_key"] = event_stage.event_date.dt.strftime("%Y%m%d").astype(int)
    event_stage[["event_id", "person_id", "item_id", "event_date", "date_key", "quantity", "amount"]].to_sql(
        "stg_event", conn, if_exists="replace", index=False)
    conn.execute(text("""
        INSERT INTO fact_event (event_key, person_key, item_key, date_key, quantity, amount)
        SELECT e.event_id, p.person_key, i.item_key, e.date_key, e.quantity, e.amount
        FROM stg_event e
        JOIN dim_person_scd2 p
          ON p.person_id = e.person_id
         AND CAST(e.event_date AS DATE) >= p.valid_from
         AND CAST(e.event_date AS DATE) < p.valid_to
        JOIN dim_item i ON i.item_id = e.item_id
    """))
    conn.execute(text("DROP TABLE stg_event"))

with engine.connect() as conn:
    print(f"Database: {DB_PATH.name}")
    for table in ["dim_date", "dim_item", "dim_person_scd2", "fact_event"]:
        count = conn.execute(text(f"SELECT COUNT(*) FROM {table}")).scalar_one()
        print(f"{table}: {count:,} sətir")
    fact_count = conn.execute(text("SELECT COUNT(*) FROM fact_event")).scalar_one()
    print("Faktda itən hadisə:", len(events) - fact_count)
    if fact_count != len(events):
        raise RuntimeError("Bütün hadisələr fakt cədvəlinə yüklənməyib; əlaqələri yoxlayın.")

    # SQL Injection nümayişi yalnız bu lokal təlim bazasında aparılır.
    def unsafe_search(branch):
        return conn.execute(text(
            f"SELECT DISTINCT person_id, name, branch FROM dim_person_scd2 WHERE branch = '{branch}'"
        )).fetchall()
    def safe_search(branch):
        return conn.execute(text(
            "SELECT DISTINCT person_id, name, branch FROM dim_person_scd2 WHERE branch = :branch"
        ), {"branch": branch}).fetchall()
    attack = "x' OR '1'='1"
    print("Injection sınağı — zəif sorğu sətirləri:", len(unsafe_search(attack)))
    print("Injection sınağı — parametrli sorğu sətirləri:", len(safe_search(attack)))

engine.dispose()
