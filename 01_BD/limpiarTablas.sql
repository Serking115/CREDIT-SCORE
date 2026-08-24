-- Limpiar tablas para re-insertar desde cero
TRUNCATE TABLE fact_viabilidad         RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_historial_economico RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_cliente             RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_empleador           RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_producto            RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_rango_ingreso       RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_tipo_contrato       RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_tipo_ingreso        RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_sector_economico    CASCADE;
TRUNCATE TABLE dim_geografia           RESTART IDENTITY CASCADE;
TRUNCATE TABLE dim_fecha               RESTART IDENTITY CASCADE;