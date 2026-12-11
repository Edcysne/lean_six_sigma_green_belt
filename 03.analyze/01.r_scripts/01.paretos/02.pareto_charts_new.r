# ===================================================================================
#                           PARETO CHARTS
#
# This is a document that contain all the scripts to create the pareto charts 
# based on the old and new datasets (dataset_plc.xlsx and dataset_plc_final.xslx)
# ===================================================================================

# install and Load packages
install.packages(c("irr", "readxl", "qcc"))

# importing the libraries
library(irr)
library(readxl)
library(qcc)

setwd("path_here")

d <- read_excel("dataset_plc_final.xlsx",
                sheet = "Dataset",
                skip = 3,
                n_max = 443)
nrow(d)

# change the names for praticality
names(d)[1:12] <- c(
  "id_paragem",
  "semana",
  "data",
  "turno",
  "hora_inicio",
  "hora_fim",
  "duracao_min",
  "equipamento",
  "etapa_processo",
  "codigo_paragem",
  "team_leader",
  "tempo_planeado"
)

View(d)

#===================================
# 1ST PARETO CHARTS - STOPPAGE CODE
#===================================

# Paretos by equipament measured by quantity
freq <- table(d$codigo_paragem)
freq <- sort(freq, decreasing = TRUE)

pareto.chart(freq,
             main = "Pareto - Frequência de Paragens",
             ylab = "Nº de paragens",
             ylab2 = "% acumulada",
             col = heat.colors(length(freq)))

# Paretos by duracao measured by total time
d$duracao_min <- as.numeric(d$duracao_min)

dur <- tapply(d$duracao_min, d$codigo_paragem, sum, na.rm = TRUE)
dur <- sort(dur, decreasing = TRUE)

pareto.chart(dur,
             main = "Pareto - Tempo de Paragem por Código",
             ylab = "Minutos de paragem",
             ylab2 = "% acumulada",
             col = heat.colors(length(dur)))

#================================
# 2ND PARETO CHARTS - EQUIPAMENT
#================================

# Paretos by equipament measured by quantity
freq <- table(d$equipamento)
freq <- sort(freq, decreasing = TRUE)

pareto.chart(freq,
             main = "Pareto - Frequência de Paragens",
             ylab = "Nº de paragens",
             ylab2 = "% acumulada",
             col = heat.colors(length(freq)))

# Paretos by duracao measured by total time
d$duracao_min <- as.numeric(d$duracao_min)

dur <- tapply(d$duracao_min, d$equipamento, sum, na.rm = TRUE)
dur <- sort(dur, decreasing = TRUE)

pareto.chart(dur,
             main = "Pareto - Tempo de Paragem por Equipamento",
             ylab = "Minutos de paragem",
             ylab2 = "% acumulada",
             col = heat.colors(length(dur)))


#====================================
# 3RD PARETO CHARTS - ETAPA PROCESSO
#====================================

# Paretos by equipament measured by quantity
freq <- table(d$etapa_processo)
freq <- sort(freq, decreasing = TRUE)

pareto.chart(freq,
             main = "Pareto - Frequência de Paragens",
             ylab = "Nº de paragens",
             ylab2 = "% acumulada",
             col = heat.colors(length(freq)))

# Paretos by duracao measured by total time
d$duracao_min <- as.numeric(d$duracao_min)

dur <- tapply(d$duracao_min, d$etapa_processo, sum, na.rm = TRUE)
dur <- sort(dur, decreasing = TRUE)

pareto.chart(dur,
             main = "Pareto - Tempo de Paragem por Etapa de Processo",
             ylab = "Minutos de paragem",
             ylab2 = "% acumulada",
             col = heat.colors(length(dur)))

#====================================
# 4TH PARETO CHARTS - TEAM LEADER
#====================================

# Paretos by equipament measured by quantity
freq <- table(d$team_leader)
freq <- sort(freq, decreasing = TRUE)

pareto.chart(freq,
             main = "Pareto - Frequência de Paragens",
             ylab = "Nº de paragens",
             ylab2 = "% acumulada",
             col = heat.colors(length(freq)))

# Paretos by duracao measured by total time
d$duracao_min <- as.numeric(d$duracao_min)

dur <- tapply(d$duracao_min, d$team_leader, sum, na.rm = TRUE)
dur <- sort(dur, decreasing = TRUE)

pareto.chart(dur,
             main = "Pareto - Tempo de Paragem por Team Leader",
             ylab = "Minutos de paragem",
             ylab2 = "% acumulada",
             col = heat.colors(length(dur)))