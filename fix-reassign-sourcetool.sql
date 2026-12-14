-- تصحيح مرة واحدة (بلاغ ORDER-PRINTER-ZONE-REASSIGN-SOURCETOOL-ISSUE §5، 14-12-2026) —
-- صفوف metafields_change القديمة بتاعة re_assign_package_zone_bosta من غير sourceTool/metafieldKey/newValue.
-- قاعدة البيانات: ecommoda-dev-logs
--
-- الترتيب:
--   ١) انشر Worker v1.2.0 الأول.
--   ٢) سجّل Time Travel bookmark:  npx wrangler d1 time-travel info ecommoda-dev-logs
--   ٣) شغّل (أ): العدد ≈ 79 + اللي اتضاف من 14-12 لحد النشر، و missing_* = 0.
--   ٤) شغّل (ب)، وبعدها (ج) لازم يرجّع 0.
--   الـ UPDATE idempotent (شرط sourceTool IS NULL).

-- (أ) عدّ المرشّحين
SELECT COUNT(*) AS candidates, SUM(value_after IS NULL) AS missing_value_after,
       SUM(json_extract(extra,'$.field') IS NULL) AS missing_key
FROM logs
WHERE tool = 'metafields_change' AND type = 'update'
  AND json_extract(extra,'$.source') = 're_assign_package_zone_bosta'
  AND json_extract(extra,'$.sourceTool') IS NULL;

-- (ب) التصحيح
UPDATE logs
SET extra = json_set(extra,
      '$.sourceTool',      're_assign_package_zone_bosta',
      '$.metafieldKey',    json_extract(extra,'$.field'),
      '$.newValue',        value_after,
      '$.workerTimestamp', timestamp)
WHERE tool = 'metafields_change' AND type = 'update'
  AND json_extract(extra,'$.source') = 're_assign_package_zone_bosta'
  AND json_extract(extra,'$.sourceTool') IS NULL
  AND json_extract(extra,'$.field') IS NOT NULL AND value_after IS NOT NULL;

-- (ج) تحقق — لازم 0
SELECT COUNT(*) AS still_unfixed FROM logs
WHERE tool = 'metafields_change' AND type = 'update'
  AND json_extract(extra,'$.source') = 're_assign_package_zone_bosta'
  AND (json_extract(extra,'$.sourceTool') IS NULL OR json_extract(extra,'$.metafieldKey') IS NULL OR json_extract(extra,'$.newValue') IS NULL);
