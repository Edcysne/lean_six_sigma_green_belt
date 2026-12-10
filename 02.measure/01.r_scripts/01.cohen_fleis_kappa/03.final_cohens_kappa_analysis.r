# ===================================================================================
#                           COHEN'S KAPPA ANALYSIS
#
# This is a script to make the repeatibility testing in our first dataset
# The main goal of this document is to test the quality answers of our raters
# After this, we'll execute the cohen's kappa for each rater
# ===================================================================================

# Correspond to "pip install pandas" in python
install.packages(c("irr", "readxl"))

# Equivalent to "Import pandas"
library(irr)
library(readxl)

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

head(d)

# ---- AV-1 ----
# Here I'm selecting all the dataset containing the avaliador AV-1
# The , with a blank space on the right indicates to include all columns
av1 <- d[d$avaliador == "AV-1", ]
r1_1 <- av1$causa_atribuida[av1$replica == 1]
r2_2 <- av1$causa_atribuida[av1$replica == 2]

# Cohen's Kappa for the same rater to test it's reliability
k_rel1 <- kappa2(data.frame(r1_1, r2_2))
# Cohen's kappa comparying the rater answer to the true one
k_acu1 <- kappa2(data.frame(av1$causa_atribuida, av1$causa_referencia))

k_rel1
k_acu1

# ---- AV-2 ----
av2 <- d[d$avaliador == "AV-2", ]
r1_2 <- av2$causa_atribuida[av2$replica == 1]
r2_2 <- av2$causa_atribuida[av2$replica == 2]

k_rel2 <- kappa2(data.frame(r1_2, r2_2))
k_acu2 <- kappa2(data.frame(av2$causa_atribuida, av2$causa_referencia))

k_rel2
k_acu2

# ---- AV-3 ----
av3 <- d[d$avaliador == "AV-3", ]
r1_3  <- av3$causa_atribuida[av3$replica == 1]
r2_3  <- av3$causa_atribuida[av3$replica == 2]

k_rel3 <- kappa2(data.frame(r1_3, r2_3))
k_acu3 <- kappa2(data.frame(av3$causa_atribuida, av3$causa_referencia))

k_rel3
k_acu3

# ---- AV-4 ----
av4 <- d[d$avaliador == "AV-4", ]
r1_4  <- av4$causa_atribuida[av4$replica == 1]
r2_4  <- av4$causa_atribuida[av4$replica == 2]

k_rel4 <- kappa2(data.frame(r1_4, r2_4))
k_acu4 <- kappa2(data.frame(av4$causa_atribuida, av4$causa_referencia))

k_rel4
k_acu4

# ---- AV-5 ----
av5 <- d[d$avaliador == "AV-5", ]
r1_5  <- av5$causa_atribuida[av5$replica == 1]
r2_5  <- av5$causa_atribuida[av5$replica == 2]

k_rel5 <- kappa2(data.frame(r1_5, r2_5))
k_acu5 <- kappa2(data.frame(av5$causa_atribuida, av5$causa_referencia))

k_rel5
k_acu5