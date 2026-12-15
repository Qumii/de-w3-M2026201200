-- Anti-join: heç bir hadisədə istifadə olunmayan kitablar.
SELECT i.item_id, i.title
FROM dim_item i
LEFT JOIN fact_event f ON f.item_key = i.item_key
WHERE f.event_key IS NULL
ORDER BY i.item_id;
