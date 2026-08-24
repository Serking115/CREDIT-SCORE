-- Verificar cuántos registros hay en cada tabla
SELECT 'dim_fecha'            AS tabla, COUNT(*) AS registros FROM dim_fecha
UNION ALL
SELECT 'dim_geografia',                 COUNT(*) FROM dim_geografia
UNION ALL
SELECT 'dim_sector_economico',          COUNT(*) FROM dim_sector_economico
UNION ALL
SELECT 'dim_empleador',                 COUNT(*) FROM dim_empleador
UNION ALL
SELECT 'dim_tipo_ingreso',              COUNT(*) FROM dim_tipo_ingreso
UNION ALL
SELECT 'dim_tipo_contrato',             COUNT(*) FROM dim_tipo_contrato
UNION ALL
SELECT 'dim_rango_ingreso',             COUNT(*) FROM dim_rango_ingreso
UNION ALL
SELECT 'dim_producto',                  COUNT(*) FROM dim_producto
UNION ALL
SELECT 'dim_historial_economico',       COUNT(*) FROM dim_historial_economico
UNION ALL
SELECT 'dim_cliente',                   COUNT(*) FROM dim_cliente
UNION ALL
SELECT 'fact_viabilidad',               COUNT(*) FROM fact_viabilidad
ORDER BY tabla;