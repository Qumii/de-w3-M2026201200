# Qərar jurnalı — M2026201200

## 1. Dənəvərlik
**Qərar:** `fact_event` cədvəlində bir sətir bir kitab götürmə hadisəsidir (`event_id`).
**Alternativ:** bir oxucu və ya bir kitab üzrə gündəlik cəmlənmiş sətir saxlamaq.
**Səbəb:** ilkin hadisə səviyyəsi bütün analitik sorğuları yenidən hesablamağa imkan verir və məlumat itkisini azaldır.

## 2. Surroqat açar
**Qərar:** `dim_item.item_key` və `dim_person_scd2.person_key` yaradılır; generatorun `item_id` və `person_id` dəyərləri təbii açar kimi saxlanılır.
**Alternativ:** fakt cədvəlində yalnız təbii açarlardan istifadə etmək.
**Səbəb:** SCD Type 2-də eyni `person_id` üçün bir neçə versiya olmalıdır; hər versiyanı unikal ayırmaq üçün `person_key` lazımdır.

## 3. SCD Type 2
**Qərar:** filial və ya plan dəyişəndə yeni versiya yaradılır. `valid_from` daxil, `valid_to` xaric intervaldır; cari versiyanın `is_current` dəyəri TRUE olur.
**Alternativ:** köhnə sətri yeniləyən SCD Type 1.
**Səbəb:** tapşırıq keçmiş filial vəziyyətini və SCD1/SCD2 gəlir fərqini müqayisə etməyi tələb edir.

## 4. Gəlirin hesablanması
**Qərar:** gəlir `items.price * events.quantity` kimi hesablanır.
**Alternativ:** `events` faylında olmayan `amount` sütununu gözləmək.
**Səbəb:** generatorun faktiki CSV sxemində `price` kitab cədvəlində, `quantity` isə hadisə cədvəlindədir.

## 5. Filialın təyin edilməsi
**Qərar:** SCD2 hesabatında hadisə tarixinə uyğun `dim_person_scd2.branch` istifadə olunur; ayrıca `events.branch` generator tərəfindən müstəqil seçildiyi üçün SCD tarixçəsi ilə eyni sayılmır.
**Alternativ:** hadisə cədvəlinin `branch` sütununu SCD tarixçəsi kimi qəbul etmək.
**Səbəb:** generator kodu hadisə filialını şəxsin cari/keçmiş filialından asılı olmadan təsadüfi seçir. Bu səbəbdən SCD müqayisəsində vahid, izah edilə bilən qayda seçilir.
