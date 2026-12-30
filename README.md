# Regresión de ventas y marketing con datos simulados

Comparación de modelos lineales para ventas, manteniendo la misma variable objetivo y una evaluación fuera de la muestra de entrenamiento.

**Autoría:** Omar Andrés Gordillo. Proyecto de portafolio revisado a partir de ejercicios de Análisis de Datos de 2023; revisión en diciembre de 2026 con asistencia de Codex. Los ejemplos y simulaciones del curso se reconocen como material de partida.

## Vista previa

![Gráfico del proyecto](figures/02_comparacion.png)

## Hallazgos de esta ejecución

- Se generan **100 observaciones**; 70 se usan para entrenar y 30 para evaluar, sin compartir filas entre particiones.
- El modelo seleccionado por menor AIC de entrenamiento es **marketing**. Su RMSE de prueba es **0.788**, frente a **0.973** del baseline.
- Su R² ajustado de entrenamiento es **0.539**. Describe el ajuste; no sustituye la evaluación de prueba.
- Todos los modelos predicen Ventas. Los coeficientes se interpretan como cambios asociados en ventas por unidad de predictor; en el múltiple, manteniendo los otros predictores constantes.
- Una pendiente negativa para Beneficio no justifica reducir beneficios. La relación procede de la estructura simulada y no representa una intervención.
- Antes de recomendar inversión real harían falta datos de costos, temporalidad, validación adicional y un diseño que identifique efectos causales.

## Qué demuestra

Generación multivariante reproducible; exploración; regresión simple y múltiple; partición de entrenamiento y prueba; RMSE y MAE frente a una predicción base; intervalos de coeficientes y diagnóstico de residuos.

## Ejecutar

Requiere R 4.4 o posterior. Desde la carpeta de este proyecto:

```sh
Rscript install.R
Rscript analysis.R
Rscript -e 'rmarkdown::render("report.Rmd")'
```

El último paso es opcional y requiere Pandoc, incluido con RStudio. En RStudio también se puede abrir `report.Rmd` y usar **Knit**. La ejecución usa rutas relativas y no descarga datos ni instala paquetes automáticamente.

## Resultados

Las tablas se generan en `results/`, las figuras en `figures/` y las conclusiones en [results/conclusiones.md](results/conclusiones.md). El informe HTML reúne el método, los resultados y los gráficos. `results/session-info.txt` registra las versiones utilizadas.

## Alcance y límites

Es un caso didáctico con datos simulados, sin moneda ni escala económica real. Las asociaciones se incorporan al generador y no demuestran causalidad ni rentabilidad. La selección de modelos usa AIC de entrenamiento; la prueba se reserva para evaluación y no se usa para escoger el ganador.

## Origen y créditos

Revisión de `Laboratorios/Laboratorio 5.Rmd` (2023). Se conserva la matriz de covarianzas y las medias del ejercicio docente. Se añade semilla, partición, comparación con baseline y correcciones de interpretación. Se omiten ejemplos ajenos al caso de marketing.

Consulta [SOURCES.md](SOURCES.md) para la procedencia. No se asigna una licencia nueva a los datos ni al material docente de terceros.

## Verificación

El análisis y el informe HTML se ejecutaron correctamente con R 4.4.3, ggplot2 4.0.5, rmarkdown 2.32 y Pandoc 3.15. Se comprobaron los conteos, denominadores o particiones dentro del análisis, según el caso.

Para recrear el entorno probado con Conda:

```sh
conda env create -f environment.yml
conda activate marketing-regression-r
```

[Detalle de correcciones](CHANGES.md) · [Huella de los archivos originales](original-manifest.json)
