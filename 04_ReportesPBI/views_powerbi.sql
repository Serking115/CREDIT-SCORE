-- ============================================================
-- VISTAS PARA POWER BI — CreditScore Predict
-- Ejecutar en pgAdmin sobre la BD creditscoretest
-- Cada vista es una tabla plana lista para importar a PBI
-- ============================================================


-- ============================================================
-- VISTA 1: PRINCIPAL — Tabla de hechos con todas las dimensiones
-- Es la vista más importante. Une fact_viabilidad con todas
-- sus dimensiones en una sola tabla desnormalizada.
-- Usar como tabla base para la mayoría de reportes.
-- ============================================================
CREATE OR REPLACE VIEW vw_fact_viabilidad_completa AS
SELECT
    -- Identificadores
    f.id_numero_solicitud,
    f.viabilidad_credito_solicitado,

    -- Dimensión Fecha
    fe.fecha                        AS fecha_evaluacion,
    fe.anio                         AS anio_evaluacion,
    fe.trimestre                    AS trimestre_evaluacion,
    fe.mes                          AS mes_evaluacion,
    fe.nombre_mes                   AS nombre_mes_evaluacion,
    fe.nombre_dia                   AS nombre_dia_evaluacion,
    fe.es_fin_de_mes,
    fe.es_laborable,

    -- Dimensión Cliente
    c.cliente_id_natural,
    c.tipo_identificacion,
    c.numero_identificacion,
    c.nombre_completo,
    c.fecha_nacimiento,
    c.segmento,
    DATE_PART('year', AGE(c.fecha_nacimiento)) AS edad_cliente,

    -- Dimensión Geografía
    g.ciudad,
    g.departamento,
    g.latitud,
    g.longitud,

    -- Dimensión Producto
    p.nombre                        AS producto,
    p.categoria                     AS categoria_producto,
    p.subcategoria                  AS subcategoria_producto,

    -- Dimensión Tipo Ingreso
    ti.tipo_ingreso,

    -- Dimensión Tipo Contrato
    tc.codigo                       AS tipo_contrato,
    tc.descripcion                  AS descripcion_contrato,

    -- Dimensión Empleador
    e.nit                           AS nit_empleador,
    e.nombre                        AS nombre_empleador,
    e.tamano_empresa,
    e.antiguedad_empresa,

    -- Dimensión Sector Económico
    se.sector_descripcion,
    se.sector_macrosector,

    -- Dimensión Rango Ingreso
    ri.rango_smmlv,
    ri.ingreso_min                  AS rango_ingreso_min,
    ri.ingreso_max                  AS rango_ingreso_max,

    -- Dimensión Historial Económico
    h.creditos_actuales,
    h.creditos_cerrados,
    h.dias_mora_historica,
    h.numero_reportes_centrales,
    h.meses_reporte_negativo,

    -- Métricas financieras
    f.ingreso_bruto,
    f.deducciones,
    f.ingreso_neto,
    f.ingreso_disponible,
    f.antiguedad_meses,
    f.personas_a_cargo,

    -- Campos de auditoría
    f.created_at                    AS fecha_carga_etl

FROM fact_viabilidad f
LEFT JOIN dim_fecha              fe  ON f.fecha_evaluacion_key    = fe.fecha_key
LEFT JOIN dim_cliente             c  ON f.cliente_key             = c.cliente_key
LEFT JOIN dim_geografia           g  ON c.geografia_key           = g.geografia_key
LEFT JOIN dim_producto            p  ON f.producto_key            = p.producto_key
LEFT JOIN dim_tipo_ingreso        ti ON f.tipo_ingreso_key        = ti.tipo_ingreso_key
LEFT JOIN dim_tipo_contrato       tc ON f.tipo_contrato_key       = tc.tipo_contrato_key
LEFT JOIN dim_empleador           e  ON f.empleador_key           = e.empleador_key
LEFT JOIN dim_sector_economico    se ON e.sector_ciiu             = se.sector_codigo_ciiu
LEFT JOIN dim_rango_ingreso       ri ON f.rango_ingreso_key       = ri.rango_ingreso_key
LEFT JOIN dim_historial_economico h  ON f.historial_economico_key = h.id_historial;


-- ============================================================
-- VISTA 2: RESUMEN POR SEGMENTO Y VIABILIDAD
-- Para gráficos de barras y torta: distribución de viabilidad
-- por segmento de cliente.
-- ============================================================
CREATE OR REPLACE VIEW vw_resumen_segmento AS
SELECT
    c.segmento,
    f.viabilidad_credito_solicitado,
    COUNT(*)                        AS total_solicitudes,
    AVG(f.ingreso_bruto)            AS ingreso_bruto_promedio,
    AVG(f.ingreso_disponible)       AS ingreso_disponible_promedio,
    AVG(f.personas_a_cargo)         AS personas_a_cargo_promedio,
    SUM(f.ingreso_bruto)            AS ingreso_bruto_total
FROM fact_viabilidad f
LEFT JOIN dim_cliente c ON f.cliente_key = c.cliente_key
GROUP BY c.segmento, f.viabilidad_credito_solicitado;


-- ============================================================
-- VISTA 3: RESUMEN TEMPORAL — Solicitudes por mes y año
-- Para gráficos de línea y tendencia temporal.
-- ============================================================
CREATE OR REPLACE VIEW vw_tendencia_temporal AS
SELECT
    fe.anio,
    fe.trimestre,
    fe.mes,
    fe.nombre_mes,
    fe.anio || '-' || LPAD(fe.mes::TEXT, 2, '0') AS periodo,
    f.viabilidad_credito_solicitado,
    COUNT(*)                        AS total_solicitudes,
    AVG(f.ingreso_bruto)            AS ingreso_promedio,
    AVG(f.ingreso_disponible)       AS disponible_promedio,
    SUM(CASE WHEN f.viabilidad_credito_solicitado = 'VIABLE'      THEN 1 ELSE 0 END) AS viables,
    SUM(CASE WHEN f.viabilidad_credito_solicitado = 'NO VIABLE'   THEN 1 ELSE 0 END) AS no_viables,
    SUM(CASE WHEN f.viabilidad_credito_solicitado = 'EN REVISIÓN' THEN 1 ELSE 0 END) AS en_revision
FROM fact_viabilidad f
LEFT JOIN dim_fecha fe ON f.fecha_evaluacion_key = fe.fecha_key
GROUP BY fe.anio, fe.trimestre, fe.mes, fe.nombre_mes, f.viabilidad_credito_solicitado
ORDER BY fe.anio, fe.mes;


-- ============================================================
-- VISTA 4: RESUMEN GEOGRÁFICO — Solicitudes por ciudad/dpto
-- Para mapas y visualizaciones geográficas en PBI.
-- Incluye coordenadas para el visual de mapa.
-- ============================================================
CREATE OR REPLACE VIEW vw_resumen_geografico AS
SELECT
    g.ciudad,
    g.departamento,
    g.latitud,
    g.longitud,
    COUNT(f.id_numero_solicitud)    AS total_solicitudes,
    AVG(f.ingreso_bruto)            AS ingreso_promedio,
    SUM(CASE WHEN f.viabilidad_credito_solicitado = 'VIABLE'    THEN 1 ELSE 0 END) AS viables,
    SUM(CASE WHEN f.viabilidad_credito_solicitado = 'NO VIABLE' THEN 1 ELSE 0 END) AS no_viables,
    ROUND(
        100.0 * SUM(CASE WHEN f.viabilidad_credito_solicitado = 'VIABLE' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 1
    )                               AS tasa_viabilidad_pct
FROM fact_viabilidad f
LEFT JOIN dim_cliente   c ON f.cliente_key   = c.cliente_key
LEFT JOIN dim_geografia g ON c.geografia_key = g.geografia_key
GROUP BY g.ciudad, g.departamento, g.latitud, g.longitud;


-- ============================================================
-- VISTA 5: PERFIL DE RIESGO — Historial crediticio vs viabilidad
-- Para análisis de riesgo: cómo se relacionan mora, reportes
-- en centrales y créditos activos con la decisión final.
-- ============================================================
CREATE OR REPLACE VIEW vw_perfil_riesgo AS
SELECT
    f.viabilidad_credito_solicitado,
    c.segmento,
    ri.rango_smmlv,
    COUNT(*)                            AS total,
    AVG(h.dias_mora_historica)          AS mora_promedio_dias,
    AVG(h.numero_reportes_centrales)    AS reportes_centrales_promedio,
    AVG(h.creditos_actuales)            AS creditos_activos_promedio,
    AVG(h.meses_reporte_negativo)       AS meses_reporte_neg_promedio,
    AVG(f.ingreso_disponible)           AS ingreso_disponible_promedio,
    AVG(f.antiguedad_meses)             AS antiguedad_laboral_promedio
FROM fact_viabilidad f
LEFT JOIN dim_cliente             c  ON f.cliente_key             = c.cliente_key
LEFT JOIN dim_historial_economico h  ON f.historial_economico_key = h.id_historial
LEFT JOIN dim_rango_ingreso       ri ON f.rango_ingreso_key       = ri.rango_ingreso_key
GROUP BY f.viabilidad_credito_solicitado, c.segmento, ri.rango_smmlv;


-- ============================================================
-- VISTA 6: RESUMEN POR PRODUCTO Y SECTOR
-- Para análisis de qué productos solicita cada sector económico
-- y cuál es la tasa de viabilidad por combinación.
-- ============================================================
CREATE OR REPLACE VIEW vw_producto_sector AS
SELECT
    p.nombre                        AS producto,
    p.categoria                     AS categoria_producto,
    se.sector_macrosector,
    se.sector_descripcion,
    e.tamano_empresa,
    COUNT(*)                        AS total_solicitudes,
    ROUND(
        100.0 * SUM(CASE WHEN f.viabilidad_credito_solicitado = 'VIABLE' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 1
    )                               AS tasa_viabilidad_pct,
    AVG(f.ingreso_bruto)            AS ingreso_promedio,
    AVG(f.ingreso_disponible)       AS disponible_promedio
FROM fact_viabilidad f
LEFT JOIN dim_producto         p  ON f.producto_key  = p.producto_key
LEFT JOIN dim_empleador        e  ON f.empleador_key = e.empleador_key
LEFT JOIN dim_sector_economico se ON e.sector_ciiu   = se.sector_codigo_ciiu
GROUP BY p.nombre, p.categoria, se.sector_macrosector, se.sector_descripcion, e.tamano_empresa;


-- ============================================================
-- VISTA 7: KPIs EJECUTIVOS — Métricas clave para tarjetas
-- Para las tarjetas (card visuals) del dashboard principal.
-- ============================================================
CREATE OR REPLACE VIEW vw_kpis_ejecutivos AS
SELECT
    COUNT(*)                                            AS total_solicitudes,
    SUM(CASE WHEN viabilidad_credito_solicitado = 'VIABLE'      THEN 1 ELSE 0 END) AS total_viables,
    SUM(CASE WHEN viabilidad_credito_solicitado = 'NO VIABLE'   THEN 1 ELSE 0 END) AS total_no_viables,
    SUM(CASE WHEN viabilidad_credito_solicitado = 'EN REVISIÓN' THEN 1 ELSE 0 END) AS total_en_revision,
    ROUND(100.0 * SUM(CASE WHEN viabilidad_credito_solicitado = 'VIABLE' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0), 2)                       AS tasa_viabilidad_pct,
    ROUND(AVG(ingreso_bruto)::NUMERIC, 0)               AS ingreso_bruto_promedio,
    ROUND(AVG(ingreso_disponible)::NUMERIC, 0)          AS ingreso_disponible_promedio,
    ROUND(AVG(antiguedad_meses)::NUMERIC, 1)            AS antiguedad_laboral_promedio,
    ROUND(AVG(personas_a_cargo)::NUMERIC, 1)            AS personas_a_cargo_promedio
FROM fact_viabilidad;

