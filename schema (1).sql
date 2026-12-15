-- Həftə 3 | M2026201200 | Kitabxana
-- Dənəvərlik: fact_event cədvəlində hər sətir bir kitab götürmə hadisəsidir.

CREATE TABLE dim_date (
    date_key INTEGER PRIMARY KEY,             -- YYYYMMDD
    full_date DATE NOT NULL UNIQUE,
    year SMALLINT NOT NULL,
    month SMALLINT NOT NULL CHECK (month BETWEEN 1 AND 12),
    day SMALLINT NOT NULL CHECK (day BETWEEN 1 AND 31),
    weekday SMALLINT NOT NULL CHECK (weekday BETWEEN 0 AND 6),
    year_month VARCHAR NOT NULL
);

CREATE TABLE dim_item (
    item_key INTEGER PRIMARY KEY,              -- surroqat açar
    item_id INTEGER NOT NULL UNIQUE,           -- generatorun təbii açarı
    title VARCHAR NOT NULL,
    category VARCHAR NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE dim_person_scd2 (
    person_key INTEGER PRIMARY KEY,            -- hər versiya üçün surroqat açar
    person_id INTEGER NOT NULL,                -- şəxsin təbii açarı
    name VARCHAR NOT NULL,
    branch VARCHAR NOT NULL,
    plan VARCHAR NOT NULL CHECK (plan IN ('standart', 'premium')),
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,                    -- son tarix daxil deyil
    is_current BOOLEAN NOT NULL,
    CHECK (valid_from < valid_to)
);

CREATE TABLE fact_event (
    event_key INTEGER PRIMARY KEY,             -- event_id
    person_key INTEGER NOT NULL REFERENCES dim_person_scd2(person_key),
    item_key INTEGER NOT NULL REFERENCES dim_item(item_key),
    date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 4),
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0)
);
