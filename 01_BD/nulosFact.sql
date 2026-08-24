-- Cuántos nulos tiene cada FK en fact_viabilidad
SELECT 
    COUNT(*) AS total_filas,
    COUNT(cliente_key)            AS con_cliente_key,
    SUM(CASE WHEN cliente_key IS NULL THEN 1 ELSE 0 END) AS nulos_cliente_key,
    COUNT(rango_ingreso_key)      AS con_rango_ingreso_key,
    SUM(CASE WHEN rango_ingreso_key IS NULL THEN 1 ELSE 0 END) AS nulos_rango_ingreso_key,
    COUNT(historial_economico_key) AS con_historial_key,
    SUM(CASE WHEN historial_economico_key IS NULL THEN 1 ELSE 0 END) AS nulos_historial_key
FROM fact_viabilidad;