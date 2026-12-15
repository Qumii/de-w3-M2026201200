# Həftə 3 fərdi tapşırıq hesabatı

**Tələbə ID:** M2026201200  
**Domen:** Kitabxana  
**Filiallar:** Səbail, Xətai və Nərimanov.

## 1. Domenin təhlili
Kitabxana sistemində oxucular qeydiyyata alınır, kitablar kataloqa əlavə edilir və oxucular kitab götürürlər. Hər götürmə hadisəsi tarix, oxucu, kitab və miqdar məlumatları ilə qeydə alınır. Oxucular filial və plan üzrə dəyişiklik edə bildiyindən bu dəyişikliklərin tarixçəsi ayrıca saxlanılır. Analitik sistem filiallar üzrə aylıq hadisə sayını, gəliri, populyar kitabları və dəyişikliklərin təsirini təhlil edir.

**Fakt cədvəlinin dənəvərliyi:** `fact_event` cədvəlində hər sətir bir unikal kitab götürmə hadisəsini (`event_id`) təmsil edir.

## 2. Ulduz sxemi
Mərkəzdə `fact_event`, ətrafında `dim_date`, `dim_item` və `dim_person_scd2` ölçüləri yerləşir. Fakt cədvəli hadisənin miqdarını və gəlirini, ölçülər isə tarix, kitab və oxucu/filial kontekstini saxlayır. Sxemin kağız üzərində çəkilmiş fotosu təhvilə əlavə edilməlidir.

## 3. Yükləmə və yoxlama
`load_w3.py` dörd fərdi CSV faylını oxuyur, tarix və kitab ölçülərini yaradır, oxucu dəyişikliklərini SCD Type 2 kimi tətbiq edir və hadisələri tarixə uyğun oxucu versiyasına bağlayır. Gəlir `kitabın qiyməti × götürülən miqdar` düsturu ilə hesablanır. Proqram cədvəl sətirlərini və fakt cədvəlinə düşməyən hadisələrin sayını çap edir. İcra zamanı alınan real nəticələr bu bölməyə əlavə edilməlidir.

## 4. SCD Type 2
Hər oxucu üçün ilkin versiya yaradılır. `changes` faylındakı hər dəyişiklik yeni versiya açır; əvvəlki versiyanın `valid_to` tarixi yeni versiyanın `valid_from` tarixi olur. Hadisə tarixi intervala düşən versiyaya qoşulur.

## 5. Analitik sorğular
`queries/` qovluğunda ayrıca SQL faylları var: ən çox versiyası olan oxucunun tarixçəsi; filial üzrə aylıq hadisə və gəlir (CTE); aylıq top-3 kitab (DENSE_RANK); aylıq gəlir artımı (LAG); istifadə olunmayan kitablar (anti-join); SCD1 və SCD2 gəlir müqayisəsi; indeksdən əvvəl/sonra EXPLAIN ANALYZE.

Sorğuların nəticələrinin ilk sətirləri və EXPLAIN ANALYZE planları real bazada icra edildikdən sonra ekran görüntüsü ilə birlikdə əlavə edilməlidir.

## 6. SQL Injection
`load_w3.py` lokal DuckDB bazasında təhlükəli sətir birləşdirmə və parametrli sorğunu müqayisə edir. `x' OR '1'='1` girişi təhlükəli sorğuda şərti genişləndirə bilər, parametrli sorğuda isə adi mətn kimi qəbul edilir. Təcrübə yalnız şəxsi lokal təlim bazasında aparılır.

## 7. Yekun
Layihə kitabxana məlumatlarını ulduz sxemi ilə analitik təhlil etmək, oxucu dəyişikliklərinin tarixçəsini qorumaq və parametrli sorğularla təhlükəsizliyi nümayiş etdirmək məqsədi daşıyır.

**Qeyd:** cədvəl sayları, sorğu nəticələri, indeksdən əvvəl/sonra ölçülən vaxtlar və ekran görüntüləri faktiki icradan sonra əlavə edilməlidir. Onları əvvəlcədən təxmin etmək olmaz.
