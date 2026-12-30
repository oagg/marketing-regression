source("R/helpers.R")
set.seed(2026)
sigma <- matrix(c(1, .7, -.5, .4, .2, .7, 1, -.3, .2, .1, -.5, -.3, 1, -.1, -.4,
                  .4, .2, -.1, 1, .5, .2, .1, -.4, .5, 1), ncol = 5)
stopifnot(min(eigen(sigma, symmetric = TRUE)$values) > 0)
# Generador normal multivariante con la misma covarianza del curso; sin dependencia de MASS.
z <- matrix(rnorm(500), ncol = 5)
data <- as.data.frame(sweep(z %*% chol(sigma), 2, c(5000,15000,7000,2000,5000), "+"))
names(data) <- c("Gastos_Marketing", "Ventas", "Beneficio", "Inversion_Red_Social", "Ingresos_Publicidad_Online")
data$id <- seq_len(nrow(data))
train_id <- sample(data$id, 70)
train <- data[data$id %in% train_id, ]; test <- data[!data$id %in% train_id, ]
stopifnot(length(intersect(train$id, test$id)) == 0)
save_table(transform(data, particion = ifelse(id %in% train_id, "entrenamiento", "prueba")), "datos_simulados")
save_table(data.frame(variable = names(train)[1:5], cor(train[1:5]), check.names = FALSE), "correlaciones_entrenamiento")
formulas <- list(marketing = Ventas ~ Gastos_Marketing, beneficio = Ventas ~ Beneficio,
  redes = Ventas ~ Inversion_Red_Social, publicidad = Ventas ~ Ingresos_Publicidad_Online,
  multiple = Ventas ~ Gastos_Marketing + Inversion_Red_Social + Ingresos_Publicidad_Online)
models <- lapply(formulas, lm, data = train)
selected <- names(which.min(vapply(models, AIC, numeric(1))))
metrics <- function(y, p) c(RMSE = sqrt(mean((y-p)^2)), MAE = mean(abs(y-p)))
comparison <- do.call(rbind, lapply(names(models), function(name) {
  m <- models[[name]]; s <- summary(m)
  errors <- metrics(test$Ventas, predict(m, newdata = test))
  data.frame(modelo = name, AIC_entrenamiento = AIC(m), R2_ajustado_entrenamiento = s$adj.r.squared,
    RMSE_prueba = errors[1], MAE_prueba = errors[2], seleccionado_por_AIC = name == selected, row.names = NULL)
}))
base_errors <- metrics(test$Ventas, rep(mean(train$Ventas), nrow(test)))
save_table(comparison, "comparacion_modelos")
save_table(data.frame(modelo = "Media de entrenamiento", RMSE = base_errors[1], MAE = base_errors[2]), "baseline")
best <- models[[selected]]
ci <- confint(best)
coefficients <- data.frame(termino = rownames(ci), estimacion = coef(best), inferior = ci[,1], superior = ci[,2], row.names = NULL)
save_table(coefficients, "coeficientes_seleccionado")
save_table(data.frame(id = test$id, ventas = test$Ventas, prediccion = predict(best, test)), "predicciones_prueba")
save_plot(ggplot(train, aes(Gastos_Marketing, Ventas)) + geom_point(color = "#206A80") +
  geom_smooth(method = "lm", formula = y ~ x, color = "#C46C27") +
  labs(title = "Ventas y gastos de marketing: entrenamiento", subtitle = "Datos simulados; la relación no acredita un efecto causal", x = "Gastos de marketing (unidades simuladas)", y = "Ventas (unidades simuladas)"), "01_relacion")
save_plot(ggplot(comparison, aes(reorder(modelo, RMSE_prueba), RMSE_prueba)) + geom_col(fill = "#206A80") +
  geom_hline(yintercept = base_errors[1], linetype = 2, color = "#C46C27") + coord_flip() +
  labs(title = "Error de prueba de los modelos", subtitle = "Línea: predicción base con la media de entrenamiento", x = NULL, y = "RMSE"), "02_comparacion")
diagnostic <- data.frame(ajuste = fitted(best), residuo = residuals(best))
save_plot(ggplot(diagnostic, aes(ajuste, residuo)) + geom_point(color = "#206A80") + geom_hline(yintercept = 0, linetype = 2) +
  labs(title = paste("Residuos del modelo", selected), x = "Ventas ajustadas", y = "Residuo"), "03_residuos")
save_plot(ggplot(diagnostic, aes(sample = residuo)) + stat_qq(color = "#206A80") + stat_qq_line() +
  labs(title = "Diagnóstico Q–Q de residuos", x = "Cuantil teórico normal", y = "Cuantil observado"), "04_qq")
best_row <- comparison[comparison$modelo == selected, ]
write_findings(c(
  "- Se generan **100 observaciones**; 70 se usan para entrenar y 30 para evaluar, sin compartir filas entre particiones.",
  sprintf("- El modelo seleccionado por menor AIC de entrenamiento es **%s**. Su RMSE de prueba es **%.3f**, frente a **%.3f** del baseline.", selected, best_row$RMSE_prueba, base_errors[1]),
  sprintf("- Su R² ajustado de entrenamiento es **%.3f**. Describe el ajuste; no sustituye la evaluación de prueba.", best_row$R2_ajustado_entrenamiento),
  "- Todos los modelos predicen Ventas. Los coeficientes se interpretan como cambios asociados en ventas por unidad de predictor; en el múltiple, manteniendo los otros predictores constantes.",
  "- Una pendiente negativa para Beneficio no justifica reducir beneficios. La relación procede de la estructura simulada y no representa una intervención.",
  "- Antes de recomendar inversión real harían falta datos de costos, temporalidad, validación adicional y un diseño que identifique efectos causales."
))

save_session()
