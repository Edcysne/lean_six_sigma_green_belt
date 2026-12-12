# ===================================================================================
#                                   FASE IMPROVE
# ===================================================================================

install.packages("readxl")
library(readxl)

setwd("path_here")

alfa <- 0.05

ler <- function(caminho, n) {
  d <- read_excel(caminho, sheet = "Dataset", skip = 3, n_max = n)
  names(d)[1:12] <- c(
    "id_paragem", "semana", "data", "turno", "hora_inicio", "hora_fim",
    "duracao_min", "equipamento", "etapa_processo", "codigo_paragem",
    "team_leader", "tempo_planeado"
  )
  d$duracao_min <- as.numeric(d$duracao_min)
  d
}

antes  <- ler("03.analyze/dataset_plc_final.xlsx", 422)
depois <- ler("04.improve/dataset_plc_pos_intervencao.xlsx", 104)

# Antes : 22.050 (manha) + 20.580 (tarde) + 17.600 (noite), 45 dias uteis
# Depois: 20 dias uteis x (490 + 490 + 400), os tres turnos em todos os dias
plan_antes  <- 60230
plan_depois <- 20 * (490 + 490 + 400)   # 27.600

# ===================================================================================
# 1. CARACTERIZACAO DOS DOIS PERIODOS
# ===================================================================================

caracteriza <- function(d, planeado, etiqueta) {
  perdido <- sum(d$duracao_min)
  data.frame(
    periodo        = etiqueta,
    paragens       = nrow(d),
    tempo_planeado = planeado,
    tempo_perdido  = round(perdido, 1),
    taxa_pct       = round(100 * perdido / planeado, 4),
    freq_por_1000  = round(1000 * nrow(d) / planeado, 2),
    duracao_media  = round(mean(d$duracao_min), 2),
    duracao_mediana= round(median(d$duracao_min), 2)
  )
}

resumo <- rbind(
  caracteriza(antes,  plan_antes,  "Antes (sem. 29-38)"),
  caracteriza(depois, plan_depois, "Depois (sem. 43-46)")
)
print(resumo)

# Antes : 422 paragens · 6.683,1 min · taxa 11,0960% · 7,01 paragens/1.000 min
# Depois: 104 paragens · 1.567,2 min · taxa  5,6783% · 3,77 paragens/1.000 min

reducao_taxa <- 1 - (sum(depois$duracao_min)/plan_depois) / (sum(antes$duracao_min)/plan_antes)
reducao_freq <- 1 - (nrow(depois)/plan_depois) / (nrow(antes)/plan_antes)
round(100 * reducao_taxa, 2)   # 48,83 % -> reducao do tempo perdido
round(100 * reducao_freq, 2)   # 46,22 % -> reducao da frequencia

# ===================================================================================
# 2. DURACAO DAS PARAGENS: WILCOXON-MANN-WHITNEY
# ===================================================================================
# H0: a duracao das paragens distribui-se de igual modo nos dois periodos
# H1: a duracao das paragens difere entre os dois periodos

median(antes$duracao_min)    # 12,10 min
median(depois$duracao_min)   # 12,40 min

wilcox.test(antes$duracao_min, depois$duracao_min,
            alternative = "two.sided", exact = FALSE)

# W = 22.208 · p = 0,850 -> nao se rejeita H0


# ===================================================================================
# 3. TAXA DE PARAGEM NAO PLANEADA: TESTE DE DUAS PROPORCOES
# ===================================================================================
# H0: a proporcao de tempo planeado perdido e igual nos dois periodos
# H1: a proporcao de tempo planeado perdido e inferior no periodo posterior

perdidos  <- c(round(sum(antes$duracao_min)), round(sum(depois$duracao_min)))
planeados <- c(plan_antes, plan_depois)

prop.test(perdidos, planeados, alternative = "two.sided", correct = TRUE)
# X-squared = 652,2 · gl = 1 · p < 2,2e-16 -> rejeita-se H0
# prop 1 = 0,1110   prop 2 = 0,0568

poisson.test(c(nrow(depois), nrow(antes)), c(plan_depois, plan_antes))
# racio de taxas = 0,538 · IC 95% [0,430 ; 0,668] · p = 2,6e-09

# ===================================================================================
# 4. CAPACIDADE DO PROCESSO: RENDIMENTO, DPMO E NIVEL SIGMA
# ===================================================================================
# Oportunidade de defeito: cada minuto de tempo planeado
# Defeito              : cada minuto efetivamente perdido em paragem nao planeada

capacidade <- function(perdido, planeado, etiqueta) {
  taxa  <- perdido / planeado
  yield <- 1 - taxa
  dpmo  <- taxa * 1e6
  z_lp  <- qnorm(yield)          # nivel sigma de longo prazo
  data.frame(
    cenario   = etiqueta,
    taxa_pct  = round(100 * taxa, 2),
    yield_pct = round(100 * yield, 2),
    dpmo      = round(dpmo),
    sigma_lp  = round(z_lp, 2),
    sigma_cp  = round(z_lp + 1.5, 2)   # deslocamento convencional de 1,5 sigma
  )
}

capac <- rbind(
  capacidade(sum(antes$duracao_min),  plan_antes,  "Linha de base validada"),
  capacidade(sum(depois$duracao_min), plan_depois, "Apos o piloto"),
  capacidade(0.0444 * plan_depois,    plan_depois, "Objetivo do Project Charter")
)
print(capac)

# Linha de base validada : taxa 11,10% · yield 88,90% · DPMO 110.960 · sigma cp 2,72
# Apos o piloto          : taxa  5,68% · yield 94,32% · DPMO  56.783 · sigma cp 3,08
# Objetivo do Charter    : taxa  4,44% · yield 95,56% · DPMO  44.400 · sigma cp 3,20

copq <- 178492
round(copq * reducao_taxa)        # 87.150 EUR/ano  (objetivo do Charter: 107.095)

# ===================================================================================
# 4.1 COMPARACAO POR CATEGORIA DE CAUSA (normalizada pelo tempo planeado)
# ===================================================================================

por_categoria <- function(d, planeado) {
  a <- aggregate(duracao_min ~ codigo_paragem, data = d, FUN = sum)
  a$min_por_1000 <- 1000 * a$duracao_min / planeado
  a[, c("codigo_paragem", "min_por_1000")]
}

cat_antes  <- por_categoria(antes,  plan_antes)
cat_depois <- por_categoria(depois, plan_depois)
comp <- merge(cat_antes, cat_depois, by = "codigo_paragem",
              suffixes = c("_antes", "_depois"))
comp$reducao_pct <- round(100 * (1 - comp$min_por_1000_depois / comp$min_por_1000_antes), 1)
comp <- comp[order(-comp$min_por_1000_antes), ]
print(comp)

# Sobreaquecimento e falha do transformador: -70,0% (frente termica)
# Paragem para retrabalho                  : -45,0% (efeito a jusante da frente termica)
# Restantes oito categorias                : -10,0% (efeito colateral da manutencao preventiva)

# Grafico de barras comparativo -> figura do Anexo L
m <- t(as.matrix(comp[, c("min_por_1000_antes", "min_por_1000_depois")]))
colnames(m) <- comp$codigo_paragem
par(mar = c(12, 4.5, 3, 1))
barplot(m, beside = TRUE, las = 2, cex.names = 0.7,
        col = c("grey60", "steelblue"),
        ylab = "minutos perdidos por 1.000 minutos planeados",
        main = "Tempo perdido por categoria de causa: antes e depois da intervencao")
legend("topright", legend = c("Antes (sem. 29-38)", "Depois (sem. 43-46)"),
       fill = c("grey60", "steelblue"), bty = "n")

# ===================================================================================
# 5. ESTRATIFICACAO POR TURNO (complementar)
# ===================================================================================

plan_turno_antes  <- c(Morning = 22050, Afternoon = 20580, Evening = 17600)
plan_turno_depois <- c(Morning =  9800, Afternoon =  9800, Evening =  8000)

taxa_turno <- function(d, planeado) {
  s <- tapply(d$duracao_min, d$turno, sum)
  round(100 * s[names(planeado)] / planeado, 2)
}

turnos <- data.frame(
  turno       = names(plan_turno_antes),
  taxa_antes  = as.numeric(taxa_turno(antes,  plan_turno_antes)),
  taxa_depois = as.numeric(taxa_turno(depois, plan_turno_depois))
)
turnos$reducao_pct <- round(100 * (1 - turnos$taxa_depois / turnos$taxa_antes), 1)
print(turnos)

# Manha    : 9,35% -> 4,79%  (-48,8%)
# Tarde    : 9,63% -> 4,94%  (-48,7%)
# Noite    : 14,99% -> 7,67% (-48,8%)