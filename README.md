# Modelamiento — Actividad Autónoma 2

**Universidad Nacional de Chimborazo · Facultad de Ingeniería · Carrera de Ciencia de Datos**

> **Unidad 1:** Introducción al modelado de datos y predicción  
> **Tema 2:** Regresión múltiple y evaluación de modelos

**Autor:** Camilo Enrique Morocho Vinueza, Leandre Jeshua Luzuriaga Chaves, Víctor Erick Acaro Bustos

*Abril 2026*

---

## Descripción

Este proyecto aplica un modelo de **Regresión Lineal Múltiple** sobre el dataset *Advertising*, con el objetivo de cuantificar el impacto de la inversión publicitaria en tres canales —TV, Radio y Periódico— sobre el volumen de ventas, y de validar la capacidad predictiva del modelo mediante una partición Train/Test.

---

## Objetivo

1. Construir un modelo estadísticamente significativo y parsemonioso que aísle el efecto marginal de cada canal publicitario.
2. Validar su capacidad de generalización sobre datos no vistos durante el entrenamiento, garantizando inferencias aplicables a nuevos escenarios de inversión.

---

## Dataset

**Fuente:** `advertising.csv` (archivo local en `data/raw/`)

| Variable | Tipo | Descripción |
|----------|------|-------------|
| `TV` | Numérica continua | Inversión en TV (miles de dólares) |
| `Radio` | Numérica continua | Inversión en Radio (miles de dólares) |
| `Newspaper` | Numérica continua | Inversión en Periódico (miles de dólares) |
| `Sales` | Numérica continua | Ventas generadas (miles de unidades) |

- **Observaciones:** 200 filas
- **Sin valores faltantes**

---

## Estructura del análisis

```
1. Análisis Exploratorio de Datos (EDA)
   1.1  Estadísticos descriptivos
   1.2  Matriz de correlación (Pearson)
   1.3  Análisis de distribución univariante (histogramas + densidad)
   1.4  Detección de valores atípicos (boxplots)
2. Modelamiento y Diagnóstico Estadístico
   2.1  Ajuste del modelo completo (TV + Radio + Newspaper)
   2.2  Optimización por Backward Stepwise Elimination (AIC)
   2.3  Diagnóstico de multicolinealidad (VIF)
   2.4  Validación de supuestos mediante análisis de residuos
3. Despliegue Predictivo y Validación Externa
   3.1  Partición Train/Test (80% / 20%)
   3.2  Re-entrenamiento y predicción
   3.3  Cuantificación del error (RMSE y MAE)
   3.4  Visualización del ajuste predictivo
```

---

## Resultados principales

### Correlaciones con Ventas

| Canal | Correlación (Pearson) |
|-------|-----------------------|
| TV | 0.78 — moderada-fuerte |
| Radio | 0.58 — moderada |
| Newspaper | 0.23 — débil |

### Modelo completo vs. modelo óptimo

El proceso de **Backward Stepwise Elimination** descartó la variable `Newspaper` (p-value = 0.86), ya que no aportaba capacidad explicativa significativa en presencia de TV y Radio.

### Ecuación del modelo óptimo

$$\hat{Sales} = 2.92 + 0.05 \cdot TV + 0.19 \cdot Radio$$

### Coeficientes e interpretación

| Parámetro | Estimación | Significado |
|-----------|-----------|-------------|
| Intercepto | 2.92 | Ventas base esperadas (2,920 unidades) con inversión cero en todos los canales |
| TV | 0.0457 | +45.75 unidades de venta por cada $1,000 adicionales invertidos en TV |
| Radio | 0.1879 | +187.99 unidades de venta por cada $1,000 adicionales invertidos en Radio |

### Métricas de ajuste

| Métrica | Valor |
|---------|-------|
| R² Ajustado | 0.8962 — el modelo explica el **89.62%** de la varianza en ventas |
| F-statistic | 859.6 (p-value < 2.2e-16) — significancia global confirmada |
| Error estándar residual | 1.681 miles de unidades |
| VIF (TV y Radio) | 1.003 — sin multicolinealidad |

---

## Diagnóstico de residuos

| Gráfico | Supuesto evaluado | Resultado |
|---------|-------------------|-----------|
| Residuals vs Fitted | Linealidad | Ligera curvatura en "U" — posible componente no lineal subyacente |
| Normal Q-Q | Normalidad de errores | Cumplido (desviación leve en cola inferior, obs. 131) |
| Scale-Location | Homocedasticidad | Cumplido de manera aceptable |
| Residuals vs Leverage | Valores influyentes | Sin observaciones que crucen la Distancia de Cook |

---

## Validación externa (Train/Test Split)

| Métrica | Valor |
|---------|-------|
| RMSE | 1.93 miles de unidades |
| MAE | 1.26 miles de unidades |

Las predicciones sobre el conjunto de prueba (20% de los datos) mantienen una relación estrecha con los valores reales, confirmando que el modelo **no está sobreajustado** y generaliza de manera eficiente.

---

## Conclusiones

1. **Parsimonia:** La inversión en Periódico no tiene impacto causal significativo cuando se controla por TV y Radio. Su eliminación mejoró la solidez del modelo sin reducir la capacidad explicativa.
2. **Eficiencia de canales:** La Radio presenta un retorno marginal por dólar invertido cuatro veces superior al de la TV (β = 0.188 vs. β = 0.046). Ambos canales son estrictamente necesarios y altamente significativos.
3. **Generalización:** El modelo supera la validación externa con un error promedio de ±1.26 miles de unidades (MAE), lo que lo convierte en una herramienta viable para la planificación y asignación de presupuestos publicitarios.
4. **Punto de mejora:** El análisis de residuos evidencia una leve estructura no lineal. Para iteraciones futuras, se recomienda evaluar la inclusión de un término de interacción `TV * Radio`, bajo la hipótesis de que las campañas simultáneas en ambos medios generan un efecto sinérgico.

---

## Tecnologías utilizadas

![R](https://img.shields.io/badge/R-276DC3?style=flat&logo=r&logoColor=white)

**Lenguaje:** R  
**Paquetes:** `tidyverse`, `corrplot`, `car`, `equatiomatic`, `knitr`  
**Dataset:** `advertising.csv`

---

## Archivos del repositorio

```
repositorio/
 ├── README.md
 ├── data/
 │   └── raw/
 │       └── advertising.csv
 └── actividad_autonoma2.Rmd
```
