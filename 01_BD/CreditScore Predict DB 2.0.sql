-- ============================================================================
-- PROYECTO: CreditScore Predict 
-- TIPO DE ESQUEMA: Híbrido (Estrella con jerarquías de Copo de Nieve)
-- DESCRIPCIÓN: Modelo diseñado para análisis de viabilidad crediticia.
-- La tabla central 'fact_viabilidad' se conecta a múltiples dimensiones.
-- Algunas dimensiones (como empleador y cliente) contienen relaciones hacia 
-- otras tablas para evitar redundancia de datos (Copo de Nieve).
-- ============================================================================

-- 1. TABLA DE AUDITORÍA
-- Almacena el histórico de cambios (UPDATE/DELETE) en la tabla de hechos.
CREATE TABLE auditoria_fact_viabilidad (
    id_auditoria SERIAL PRIMARY KEY,            -- Identificador único de auditoría
    id_solicitud_original INT,                  -- ID de la solicitud afectada
    datos_anteriores JSONB,                     -- Snapshot del registro previo al cambio
    operacion VARCHAR(10),                      -- Tipo de operación (UPDATE/DELETE)
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Momento del cambio
    usuario_db VARCHAR(50)                      -- Usuario de base de datos que realizó la acción
);

-- Índice para optimizar búsquedas sobre el historial de una solicitud específica.
CREATE INDEX idx_auditoria_solicitud ON auditoria_fact_viabilidad(id_solicitud_original);

-- 2. TABLAS DE DIMENSIONES

-- Dimensión de Tiempo: Facilita análisis por periodos (meses, años, trimestres).
CREATE TABLE dim_fecha (
    fecha_key INT PRIMARY KEY,                  -- Llave primaria (formato YYYYMMDD)
    fecha DATE, anio INT, trimestre INT, mes INT, dia INT,
    nombre_mes VARCHAR(20), nombre_dia VARCHAR(20),
    es_fin_de_mes BOOLEAN, es_laborable BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50),
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Geográfica: Mantiene la jerarquía ciudad-departamento y coordenadas.
CREATE TABLE dim_geografia (
    geografia_key SERIAL PRIMARY KEY,           -- Identificador único de ubicación
    ciudad VARCHAR(100), departamento VARCHAR(100),
    latitud DECIMAL(9,6), longitud DECIMAL(9,6),-- Coordenadas precisas
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50),
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Cliente: Datos maestros del solicitante. 
-- Conectada a dim_geografia (Snowflake) para conocer la ubicación del cliente.
CREATE TABLE dim_cliente (
    cliente_key SERIAL PRIMARY KEY,
    cliente_id_natural VARCHAR(50),             -- ID original del sistema fuente
    tipo_identificacion VARCHAR(10), 
    numero_identificacion VARCHAR(20), 
    nombre_completo VARCHAR(150), 
    fecha_nacimiento DATE, 
    geografia_key INT REFERENCES dim_geografia(geografia_key), -- FK a Geografía
    segmento VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Producto: Catálogo de productos ofrecidos (ej. tarjeta, libre inversión).
CREATE TABLE dim_producto (
    producto_key SERIAL PRIMARY KEY,
    producto_id_natural VARCHAR(50),
    nombre VARCHAR(100), categoria VARCHAR(50), 
    subcategoria VARCHAR(50), activo BOOLEAN,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Tipo Ingreso: Clasifica la procedencia del dinero (nómina, independiente).
CREATE TABLE dim_tipo_ingreso (
    tipo_ingreso_key SERIAL PRIMARY KEY,
    tipo_ingreso VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Tipo Contrato: Define la estabilidad laboral del cliente.
CREATE TABLE dim_tipo_contrato (
    tipo_contrato_key SERIAL PRIMARY KEY,
    codigo VARCHAR(20), descripcion VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Sector Económico: Catálogo CIIU de industrias.
CREATE TABLE dim_sector_economico (
    sector_codigo_ciiu VARCHAR(10) PRIMARY KEY, -- El código CIIU es la llave
    sector_descripcion VARCHAR(255), sector_macrosector VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Empleador: Datos de la empresa.
-- Conectada a dim_sector_economico (Snowflake) para normalizar el sector industrial.
CREATE TABLE dim_empleador (
    empleador_key SERIAL PRIMARY KEY,
    nit VARCHAR(20), nombre VARCHAR(150),
    sector_ciiu VARCHAR(10) REFERENCES dim_sector_economico(sector_codigo_ciiu), -- FK al sector
    tamano_empresa VARCHAR(20) CHECK (tamano_empresa IN ('MICRO', 'PEQUEÑA', 'MEDIANA', 'GRANDE')),
    antiguedad_empresa INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Rango Ingreso: Clasificación de ingresos según SMMLV.
CREATE TABLE dim_rango_ingreso (
    rango_ingreso_key SERIAL PRIMARY KEY,
    rango_smmlv VARCHAR(50), ingreso_min DECIMAL(18,2), ingreso_max DECIMAL(18,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- Dimensión Historial Económico: Métricas de comportamiento crediticio previo.
CREATE TABLE dim_historial_economico (
    id_historial SERIAL PRIMARY KEY,
    creditos_actuales INT, creditos_cerrados INT, dias_mora_historica INT, 
    numero_reportes_centrales INT, meses_reporte_negativo INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- 3. TABLA DE HECHOS
-- Tabla central que agrupa las transacciones de viabilidad.
-- Aquí se conectan todas las dimensiones mediante llaves foráneas (Foreign Keys).
CREATE TABLE fact_viabilidad (
    id_numero_solicitud SERIAL PRIMARY KEY,
    fecha_evaluacion_key INT REFERENCES dim_fecha(fecha_key),
    producto_key INT REFERENCES dim_producto(producto_key),
    cliente_key INT REFERENCES dim_cliente(cliente_key),
    tipo_ingreso_key INT REFERENCES dim_tipo_ingreso(tipo_ingreso_key),
    tipo_contrato_key INT REFERENCES dim_tipo_contrato(tipo_contrato_key),
    rango_ingreso_key INT REFERENCES dim_rango_ingreso(rango_ingreso_key),
    empleador_key INT REFERENCES dim_empleador(empleador_key),
    historial_economico_key INT REFERENCES dim_historial_economico(id_historial),
    ingreso_bruto DECIMAL(18,2), deducciones DECIMAL(18,2), ingreso_neto DECIMAL(18,2), 
    ingreso_disponible DECIMAL(18,2), antiguedad_meses INT, 
    viabilidad_credito_solicitado VARCHAR(20) 
        CHECK (viabilidad_credito_solicitado IN ('VIABLE', 'NO VIABLE', 'EN REVISIÓN')), 
    personas_a_cargo INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, created_by VARCHAR(50), 
    updated_at TIMESTAMP, updated_by VARCHAR(50)
);

-- 4. LÓGICA DE AUDITORÍA
-- Función que se ejecuta automáticamente ante cada DELETE o UPDATE en la tabla de hechos.
CREATE OR REPLACE FUNCTION fn_auditoria_fact_viabilidad()
RETURNS TRIGGER AS $$
BEGIN
    -- Si la operación es eliminar, guardamos los datos antiguos.
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO auditoria_fact_viabilidad (id_solicitud_original, datos_anteriores, operacion, usuario_db)
        VALUES (OLD.id_numero_solicitud, to_jsonb(OLD), 'DELETE', CURRENT_USER);
        RETURN OLD;
    ELSE
        -- Si es actualizar, guardamos el estado antes de la modificación.
        INSERT INTO auditoria_fact_viabilidad (id_solicitud_original, datos_anteriores, operacion, usuario_db)
        VALUES (OLD.id_numero_solicitud, to_jsonb(OLD), 'UPDATE', CURRENT_USER);
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Trigger que activa la función de auditoría tras cada fila afectada.
CREATE TRIGGER trg_auditoria_fact_viabilidad
AFTER UPDATE OR DELETE ON fact_viabilidad
FOR EACH ROW EXECUTE FUNCTION fn_auditoria_fact_viabilidad();