# 📊 CreditScore Predict

Dashboard de Business Intelligence para el análisis y monitoreo en tiempo real de la **viabilidad crediticia** de clientes, desarrollado en **Power BI Desktop** y conectado en vivo a una base de datos **PostgreSQL** con modelo dimensional en esquema estrella.

---

## 🎯 Objetivo del proyecto

Responder preguntas de negocio clave sobre el otorgamiento de crédito y monitorear en tiempo real los KPIs de viabilidad crediticia: ¿qué perfiles tienen mayor probabilidad de aprobación?, ¿en qué sectores o ciudades hay más riesgo de mora?, ¿cómo evoluciona la cartera en el tiempo?

---

## 🗂️ Estructura del repositorio

```
CREDIT-SCORE/
├── 01_BD/                          # Scripts y modelo de la base de datos PostgreSQL
├── 02_DataSet/                     # Datasets utilizados para el análisis
├── 04_ReportesPBI/                 # Reportes exportados de Power BI
├── CreditScore_Dashboard_Documentacion.docx   # Documentación del dashboard
├── CreditScore_Guia_Construccion.html         # Guía paso a paso de construcción (KPIs, DAX, gráficos)
└── proyecto final.pbix.zip         # Archivo .pbix del proyecto (comprimido)
```

---

## 🏗️ Arquitectura de datos

Modelo dimensional en **esquema estrella** (con algunas cadenas snowflake), compuesto por:

**Tabla de hechos**
- `fact_viabilidad` — solicitudes de crédito, ingresos, deducciones, viabilidad

**Tablas de dimensión**
- `dim_cliente` — segmento del cliente (MASIVO, PYME, CORPORATIVO)
- `dim_tipo_contrato` — tipo de contrato laboral
- `dim_tipo_ingreso` — tipo de ingreso
- `dim_rango_ingreso` — rangos de ingreso en SMMLV
- `dim_historial_economico` — reportes en centrales de riesgo, mora histórica
- `dim_empleador` → `dim_sector_economico` — sector y tamaño de la empresa (cadena snowflake)
- `dim_geografia` — ciudad, latitud/longitud
- `dim_fecha` — jerarquía año/trimestre/mes

La base de datos se aloja en **PostgreSQL** y Power BI se conecta directamente a ella (Import/DirectQuery).

---

## 📈 El dashboard — 5 páginas

| Página | Contenido |
|---|---|
| **1. Resumen** | KPIs globales: % clientes viables, tasa de mora, tasa de rechazo, ingreso disponible, total de solicitudes |
| **2. Riesgo** | Reportes en centrales de riesgo, mora por sector económico, distribución de mora |
| **3. Financiero** | Ingreso bruto/neto/disponible, deducciones, comparativos por tipo de contrato |
| **4. Geográfico** | Mapa de Colombia por ciudad, viabilidad y mora por ubicación, top 10 ciudades |
| **5. Temporal** | Evolución mensual de solicitudes, variación año vs año, tasa de mora por trimestre |

Todas las páginas comparten **segmentadores sincronizados** (año, trimestre, viabilidad, segmento de cliente, tipo de contrato) para explorar los datos de forma cruzada.

### KPIs principales
- `Pct_Viables` — % de clientes viables (meta ≥ 60%)
- `Tasa_Mora` — tasa de mora global (meta ≤ 15%)
- `Tasa_Rechazo` — tasa de rechazo (meta ≤ 40%)
- `Ratio_Deduccion` — ratio deducción/ingreso (meta ≤ 30%)
- `DiaMora_Prom` — días de mora promedio

Todas las medidas están escritas en **DAX**, incluyendo cálculos dinámicos con `SUMMARIZE` + `TOPN` para identificar, por ejemplo, la ciudad o el año con mayor viabilidad crediticia según el contexto de filtro activo.

---

## 🛠️ Stack utilizado

- **Power BI Desktop** — modelado, visualización y medidas DAX
- **DAX** — más de 20 medidas y columnas calculadas
- **Power Query (M)** — transformación y limpieza de datos
- **PostgreSQL** — base de datos relacional, esquema estrella

---

## 🤖 Uso de IA en el desarrollo

Durante la construcción del proyecto usé asistentes de IA como apoyo, no como reemplazo del análisis:

- **Claude** — para armar y depurar las fórmulas DAX más complejas (medidas dinámicas de viabilidad, cálculos de máximo por categoría)
- **ChatGPT** — para verificar y contrastar la lógica de algunas medidas
- **GitHub Copilot** — apoyo puntual en partes específicas del desarrollo

Cada fórmula generada con IA se probó directamente en Power BI contra los resultados esperados del análisis de datos (por ejemplo, validando que el total de solicitudes coincidiera con el número real de registros) antes de darla por buena.

---

## 🚀 Cómo usarlo

1. Restaura el modelo de base de datos en PostgreSQL usando los scripts en `01_BD/`.
2. Abre el archivo `.pbix` (dentro de `proyecto final.pbix.zip`) con Power BI Desktop.
3. Actualiza la conexión de datos apuntando a tu instancia de PostgreSQL.
4. Da clic en **Actualizar** para cargar los datos y explorar el dashboard.

Para el detalle de construcción de cada KPI y gráfico (medidas DAX paso a paso), consulta `CreditScore_Guia_Construccion.html`.

---

## 👤 Autor

Sergio Esteba Duarte Tinjacá
