# =========================================================
#                           FLEISS'S KAPPA ANALYSIS
#
# The main difference of the fleiss's kappa analysis to
# the cohen's kappa analysis is that fleiss analyses the
# kappa of all raters (n>2)
# =========================================================

# Correspond to "pip install pandas" in python
install.packages(c("irr", "readxl", "tidyr"))

# Equivalent to "Import pandas"
library(irr)
library(readxl)
library(tidyr)

setwd("path_here")

d <- read_excel("msa_kappa_analysis_new.xlsx",
                sheet = "Dataset",
                skip = 3,
                n_max = 600)
nrow(d)

# View displays the data in an Excel format
View(d)

# Script Used to simplify the columns names
names(d)[1:8] <- c(
  "caso",
  "avaliador",
  "funcao",
  "replica",
  "causa_atribuida",
  "causa_referencia",
  "match",
  "chave"
)

# --------------------------------------------
#         FLEISS KAPPA WITH REPLICA 1
# --------------------------------------------

dataset1 <- d[d$replica == 1, c("caso", "funcao", "causa_atribuida")]
View(dataset1)

dataset1_wide <- dataset1 |> pivot_wider(
  names_from = "funcao",
  values_from = "causa_atribuida"
)

View(dataset1_wide[2:6])

# Fleiss Kappa calculation formula for all participants
kappam.fleiss(as.data.frame(dataset1_wide[, 2:6]), exact = FALSE, detail = TRUE)

# Fleiss Kappa calculation formula for all setters and Production Leader
kappam.fleiss(as.data.frame(dataset1_wide[, 4:6]), exact = FALSE, detail = TRUE)

# --------------------------------------------
#         FLEISS KAPPA WITH REPLICA 2
# --------------------------------------------

dataset2 <- d[d$replica == 2, c("caso", "funcao", "causa_atribuida")]
View(dataset2)

dataset2_wide <- dataset2 |> pivot_wider(
  names_from = "funcao",
  values_from = "causa_atribuida"
)

View(dataset2_wide[2:6])

# Fleiss Kappa calculation formula for all participants
kappam.fleiss(as.data.frame(dataset2_wide[, 2:6]), exact = FALSE, detail = TRUE)

# Fleiss Kappa calculation formula for all setters and Production Leader
kappam.fleiss(as.data.frame(dataset2_wide[, 4:6]), exact = FALSE, detail = TRUE)

# --------------------------------------------
#       FLEISS KAPPA WITH REPLICA 1 & 2
# --------------------------------------------

datasetg <- d[, c("caso", "replica", "funcao", "causa_atribuida")]
View(datasetg)

datasetg_wide <- datasetg |> pivot_wider(
  names_from = "funcao",
  values_from = "causa_atribuida"
)

View(datasetg_wide[2:7])

# Fleiss Kappa calculation formula for all participants
kappam.fleiss(as.data.frame(datasetg_wide[, 3:7]), exact = FALSE, detail = TRUE)

# Fleiss Kappa calculation formula for all setters and Production Leader
kappam.fleiss(as.data.frame(datasetg_wide[, 5:7]), exact = FALSE, detail = TRUE)
