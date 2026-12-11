# ===================================================================================
#                     TESTES DE HIPOTESES - FASE ANALYZE
#
# Confirmacao estatistica das causas-raiz do tempo de paragem nao planeada.
#   1. Caracterizacao da distribuicao e teste de normalidade (Anderson-Darling)
#   2. Kruskal-Wallis + teste de Dunn com correcao de Bonferroni
#   3. Qui-quadrado de independencia
#
# Dados: dataset_plc_final.xlsx, folha "Dataset" (422 paragens, semanas 29 a 38)
# ===================================================================================

install.packages("readxl")
library(readxl)

# ad.test  (Anderson-Darling)
install.packages("nortest")
library(nortest)

# skewness / kurtosis
install.packages("e1071")
library(e1071)

# dunnTest
install.packages("FSA")
library(FSA)

setwd("path_here")

d <- read_excel("dataset_plc_final.xlsx",
                sheet = "Dataset",
                skip  = 3,
                n_max = 422)

names(d)[1:12] <- c(
  "id_paragem", "semana", "data", "turno", "hora_inicio", "hora_fim",
  "duracao_min", "equipamento", "etapa_processo", "codigo_paragem",
  "team_leader", "tempo_planeado"
)

d$duracao_min <- as.numeric(d$duracao_min)
alfa <- 0.05
nrow(d)

# ===================================================================================
# 1. CARACTERIZACAO DA DISTRIBUICAO E TESTE DE NORMALIDADE
# ===================================================================================
# H0: a duracao das paragens segue distribuicao normal
# H1: a duracao das paragens nao segue distribuicao normal

summary(d$duracao_min)
sd(d$duracao_min)
skewness(d$duracao_min)                 # 2,216  -> enviesamento a direita
kurtosis(d$duracao_min, type = 3) + 3   # 9,200  -> achatamento (nao centrado)

# Anderson-Darling
ad.test(d$duracao_min)                  # A2 = 24,311 -> rejeita-se a normalidade

# Inspecao grafica complementar
hist(d$duracao_min, breaks = 30, main = "Duracao das paragens", xlab = "minutos")
qqnorm(d$duracao_min); qqline(d$duracao_min)

# Rejeitada a normalidade, segue-se a via nao parametrica sobre a variavel original.

# ===================================================================================
# 2. KRUSKAL-WALLIS
# ===================================================================================

# -----------------------------------------------------------------------------------
# 2.1  Duracao das paragens entre turnos
# -----------------------------------------------------------------------------------
# H0: a duracao das paragens distribui-se de igual modo pelos tres turnos
# H1: pelo menos um turno difere dos restantes

tapply(d$duracao_min, d$turno, median)
tapply(d$duracao_min, d$turno, length)

kruskal.test(duracao_min ~ factor(turno), data = d)
# H = 0,669 ; gl = 2 ; p = 0,716  -> nao se rejeita H0

boxplot(duracao_min ~ turno, data = d,
        main = "Duracao da paragem por turno", ylab = "minutos")

# -----------------------------------------------------------------------------
# 2.1b  Frequencia das paragens entre turnos (normalizada pelo tempo planeado)
# -----------------------------------------------------------------------------


# Morning 22050 ; Afternoon 20580 ; Evening 17600
turnos_dia <- unique(d[, c("data", "turno", "tempo_planeado")])
plan_turno <- tapply(turnos_dia$tempo_planeado, turnos_dia$turno, sum)
plan_turno

# Morning 133 ; Afternoon 124 ; Evening 165
obs_turno <- table(d$turno)
obs_turno

# taxa de paragem nao planeada por turno (%
# Morning 9,35 ; Afternoon 9,63 ; Evening 14,99
tapply(d$duracao_min, d$turno, sum) / plan_turno * 100

# -----------------------------------------------------------------------------
# 2.1c  Qui-quadrado de ajustamento: frequencia das paragens por turno
# -----------------------------------------------------------------------------
ordem <- c("Morning", "Afternoon", "Evening")

obs  <- as.numeric(obs_turno[ordem])          # 133 ; 124 ; 165
plan <- as.numeric(plan_turno[ordem])         # 22050 ; 20580 ; 17600
prop <- plan / sum(plan)

round(100 * prop, 1)                          # 36,6 % ; 34,2 % ; 29,2 %
round(sum(obs) * prop, 1)                     # esperadas: 154,5 ; 144,2 ; 123,3

ajust <- chisq.test(x = obs, p = prop)
ajust

# -----------------------------------------------------------------------------------
# 2.2  Duracao das paragens entre as tres causas vitais
# -----------------------------------------------------------------------------------
# H0: a duracao das paragens e igual nas tres categorias
# H1: pelo menos uma categoria difere das restantes

vitais <- c("SOBREAQUECIMENTO", "FALHA_DO_TRANSFORMADOR", "PARAGEM_PARA_RETRABALHO")

dv <- d[d$codigo_paragem %in% vitais, ]
dv$codigo_paragem <- factor(dv$codigo_paragem, levels = vitais)

tapply(dv$duracao_min, dv$codigo_paragem, median)
tapply(dv$duracao_min, dv$codigo_paragem, length)

# H = 14,100 ; gl = 2 ; p = 0,00087  -> rejeita-se H0
kw <- kruskal.test(duracao_min ~ codigo_paragem, data = dv)
kw

# -----------------------------------------------------------------------------------
# 2.3  Comparacoes multiplas: teste de Dunn com correcao de Bonferroni
# -----------------------------------------------------------------------------------

# Sobreaquecimento vs Falha do transformador : z = +1,197 ; p ajustado = 0,694   -> nao diferem
# Sobreaquecimento vs Paragem para retrabalho: z = +3,742 ; p ajustado = 0,00055 -> diferem
# Falha do transformador vs Retrabalho       : z = +2,450 ; p ajustado = 0,043   -> diferem
dunnTest(duracao_min ~ codigo_paragem, data = dv, method = "bonferroni")


# ===================================================================================
# 3. QUI-QUADRADO DE INDEPENDENCIA
# ===================================================================================

d$causa_agr <- ifelse(d$codigo_paragem %in% vitais, d$codigo_paragem, "OUTRAS")

tabela <- table(d$causa_agr, d$turno)
tabela

qui <- chisq.test(tabela)
qui
# chi2 = 2,897 ; gl = 6 ; p = 0,822  -> nao se rejeita H0

qui$expected          # minimo = 21,2  -> condicao de validade satisfeita

# V de Cramer (dimensao do efeito)
sqrt(as.numeric(qui$statistic) / (sum(tabela) * (min(dim(tabela)) - 1)))
# 0,059 -> associacao praticamente nula