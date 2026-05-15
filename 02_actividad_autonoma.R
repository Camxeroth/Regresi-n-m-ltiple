#Librerías
library(dplyr)
library(ggplot2)
library(corrplot)
library(car)
library(equatiomatic)




# Carga del dataset local
df_adv <- read.csv("C:/Users/PC/Desktop/Camilo/Modelamiento/Introduccion/advertising.csv")


# Eliminación de columnas de índice si existen
if("X" %in% colnames(df_adv)) df_adv <- df_adv %>% select(-X)

# Resumen descriptivo
summary(df_adv)

cor_matrix <- cor(df_adv)
corrplot(cor_matrix, method = "color", addCoef.col = "black", 
         type = "upper", tl.col = "black", diag = FALSE)

par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))

# Histograma de Ventas (Variable Dependiente)
hist(df_adv$Sales, breaks = 15, col = "steelblue", border = "white",
     main = "Distribución de Ventas (Sales)", xlab = "Ventas")
lines(density(df_adv$Sales), col = "darkblue", lwd = 2)

# Histograma de Inversión en TV
hist(df_adv$TV, breaks = 15, col = "darkorange", border = "white",
     main = "Distribución de Inversión en TV", xlab = "Inversión TV")

# Histograma de Inversión en Radio
hist(df_adv$Radio, breaks = 15, col = "forestgreen", border = "white",
     main = "Distribución de Inversión en Radio", xlab = "Inversión Radio")

# Histograma de Inversión en Newspaper
hist(df_adv$Newspaper, breaks = 15, col = "firebrick", border = "white",
     main = "Distribución de Inversión en Periódico", xlab = "Inversión Periódico")

par(mfrow = c(1, 4))
boxplot(df_adv$Sales, main = "Sales", col = "steelblue", outcol = "red", pch = 19)
boxplot(df_adv$TV, main = "TV", col = "darkorange", outcol = "red", pch = 19)
boxplot(df_adv$Radio, main = "Radio", col = "forestgreen", outcol = "red", pch = 19)
boxplot(df_adv$Newspaper, main = "Newspaper", col = "firebrick", outcol = "red", pch = 19)

# Ajuste del modelo con todos los predictores
modelo_completo <- lm(Sales ~ TV + Radio + Newspaper, data = df_adv)

# Resumen detallado del modelo
summary(modelo_completo)

# Selección automática del mejor modelo
modelo_optimo <- step(modelo_completo, direction = "backward")

# Resumen del modelo seleccionado
summary(modelo_optimo)

# Cálculo del VIF para el modelo óptimo
vif_optimo <- car::vif(modelo_optimo)
print(vif_optimo)

# Generación de la ecuación del modelo óptimo
equatiomatic::extract_eq(modelo_optimo, use_coefs = TRUE, wrap = TRUE)

par(mfrow = c(2, 2))
plot(modelo_optimo)

# Fijamos la semilla para reproducibilidad empírica
set.seed(2026)

# Definición de índices para el muestreo aleatorio (80%)
n_total <- nrow(df_adv)
indices_train <- sample(seq_len(n_total), size = floor(0.80 * n_total))

# Creación de los subconjuntos
df_train <- df_adv[indices_train, ]
df_test  <- df_adv[-indices_train, ]

# Re-entrenamiento de la estructura óptima usando SOLO el conjunto de entrenamiento
modelo_predictivo <- lm(Sales ~ TV + Radio, data = df_train)

# Generación de predicciones sobre el conjunto de prueba
predicciones <- predict(modelo_predictivo, newdata = df_test)

# Construcción de la tabla de resultados
resultados_test <- data.frame(
  Real = df_test$Sales,
  Predicho = round(predicciones, 2),
  Error_Absoluto = round(abs(df_test$Sales - predicciones), 2)
)

# Visualización de los primeros 10 casos de prueba
knitr::kable(head(resultados_test, 10), 
             caption = "Comparativa: Ventas Reales vs. Predicciones (Test Data)")

# Cálculo de RMSE (penaliza errores grandes)
rmse <- sqrt(mean((resultados_test$Real - resultados_test$Predicho)^2))

# Cálculo de MAE (error promedio lineal)
mae <- mean(resultados_test$Error_Absoluto)

cat("Root Mean Squared Error (RMSE):", round(rmse, 2), "miles de unidades\n")
cat("Mean Absolute Error (MAE):", round(mae, 2), "miles de unidades\n")

ggplot(resultados_test, aes(x = Real, y = Predicho)) +
  geom_point(color = "darkblue", size = 3, alpha = 0.7) +
  geom_abline(intercept = 0, slope = 1, color = "red", 
              linetype = "dashed", linewidth = 1.2) +
  labs(title = "Capacidad Predictiva: Ventas Reales vs. Modelo Óptimo",
       subtitle = "Conjunto de Prueba (20% de los datos)",
       x = "Ventas Reales Empíricas",
       y = "Ventas Estimadas por el Modelo") +
  theme_minimal(base_size = 12)

