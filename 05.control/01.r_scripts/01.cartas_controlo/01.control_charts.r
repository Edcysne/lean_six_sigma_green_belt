# ===================================================================================
#                      CARTAS DE CONTROLO - FASE CONTROL
#
# Monitorizacao do processo melhorado.
#   1. Agregacao diaria e limites calculados sobre a linha de base
#   2. Carta I-MR da taxa diaria de paragem: deteccao do degrau (regras de Nelson)
#   3. Carta I-MR da taxa diaria com limites proprios do processo melhorado
#   4. Carta I-MR sobre o logaritmo da duracao: gatilho do plano de reacao
#   5. Estratificacao por turno
#
# Dados: dataset_plc_final.xlsx           - 422 paragens, semanas 29 a 38 (antes)
#        dataset_plc_pos_intervencao.xlsx - 104 paragens, semanas 43 a 46 (depois)
#
# Nota sobre a escolha da carta: a carta P sobre a proporcao de minutos perdidos foi
# testada e rejeitada. O minuto perdido nao e um ensaio independente - uma paragem de
# 40 minutos produz 40 minutos correlacionados - pelo que os dados estao sobredispersos
# e os limites binomiais saem demasiado apertados. O bloco 0 quantifica-o.
# ===================================================================================

install.packages("readxl")
library(readxl)

setwd("path_here")

ler <- function(caminho, n) {
  d <- read_excel(caminho, sheet = "Dataset", skip = 3, n_max = n)
  names(d)[1:12] <- c("id_paragem","semana","data","turno","hora_inicio","hora_fim",
                      "duracao_min","equipamento","etapa_processo","codigo_paragem",
                      "team_leader","tempo_planeado")
  d$duracao_min    <- as.numeric(d$duracao_min)
  d$tempo_planeado <- as.numeric(d$tempo_planeado)
  d
}

antes  <- ler("03.analyze/dataset_plc_final.xlsx", 422)
depois <- ler("04.improve/dataset_plc_pos_intervencao.xlsx", 104)

# Agregacao por dia. O denominador NAO se deriva dos dados: um turno sem qualquer
# paragem nao deixa registo, pelo que somar os tempos planeados presentes no ficheiro
# subestimaria o tempo planeado do dia. Usa-se o tempo planeado do calendario.
PLAN_DIA_ANTES  <- 60230 / 45      # 1.338,4 min/dia: media dos 45 dias uteis (ponto 5.2)
PLAN_DIA_DEPOIS <- 490 + 490 + 400 # 1.380 min/dia: os tres turnos em todos os 20 dias

agrega <- function(d, plan_dia) {
  perdido <- tapply(d$duracao_min, d$data, sum)
  data.frame(data = names(perdido), perdido = as.numeric(perdido),
             planeado = plan_dia, taxa = 100 * as.numeric(perdido) / plan_dia)
}

dia_antes  <- agrega(antes,  PLAN_DIA_ANTES)
dia_depois <- agrega(depois, PLAN_DIA_DEPOIS)
dia_antes  <- dia_antes [order(dia_antes$data), ]
dia_depois <- dia_depois[order(dia_depois$data), ]

# ===================================================================================
# 0. POR QUE RAZAO A CARTA P FOI REJEITADA: SOBREDISPERSAO
# ===================================================================================
# Se cada minuto fosse um ensaio independente, o desvio-padrao de z seria 1.
# O factor de sobredispersao de Laney mede quanto a variabilidade real o excede.

sobredispersao <- function(dd) {
  pbar <- sum(dd$perdido) / sum(dd$planeado)
  z    <- (dd$perdido/dd$planeado - pbar) / sqrt(pbar*(1-pbar)/dd$planeado)
  mean(abs(diff(z))) / 1.128        # sigma_z
}
sobredispersao(dia_antes)    # 5,19
sobredispersao(dia_depois)   # 5,83
# A variabilidade real e cerca de cinco vezes a binomial: a carta P sinalizaria
# 28 dos 45 dias da linha de base e 10 dos 20 dias posteriores. Adota-se a carta I-MR.

# ===================================================================================
# 1. LIMITES CALCULADOS SOBRE A LINHA DE BASE
# ===================================================================================

limites_I <- function(x) {
  mrbar <- mean(abs(diff(x)))
  list(LC = mean(x), LIC = max(0, mean(x) - 2.66*mrbar), LSC = mean(x) + 2.66*mrbar,
       MRbar = mrbar, LSC_MR = 3.267*mrbar)
}

lim_base <- limites_I(dia_antes$taxa)
unlist(lim_base)     # LC = 11,10 %  LIC = 0  LSC = 24,46 %  MRbar = 5,03

# ===================================================================================
# 2. O QUE A CARTA DETETA E O QUE NAO DETETA
# ===================================================================================
# Regras declaradas antes da leitura (Nelson):
#   R1 - um ponto fora dos limites de controlo
#   R2 - nove pontos consecutivos do mesmo lado da linha central
#   R3 - seis pontos consecutivos em tendencia monotona
#
# Verificacao: aplicando ao periodo posterior os limites da linha de base, nenhuma das
# tres regras dispara. A variabilidade diaria (MRbar = 5,03 pontos percentuais) e da
# mesma ordem de grandeza do degrau produzido (5,4 pontos), pelo que uma carta de
# observacoes individuais nao tem, com 20 pontos, sensibilidade para o detetar.
# A demonstracao do efeito nao e funcao da carta: foi feita no ponto 6.4, por teste de
# hipoteses sobre 422 e 104 observacoes. A carta destina-se a vigiar o processo daqui
# em diante e a detetar regressao.

sum(dia_depois$taxa < lim_base$LIC)                 # R1: 0 pontos abaixo do LIC
sum(dia_depois$taxa < lim_base$LC)                  # 17 de 20 abaixo da linha central
r <- rle(dia_depois$taxa < lim_base$LC)
max(r$lengths[r$values])                            # R2: corrida de 7 (limiar 9)

serie <- c(dia_antes$taxa, dia_depois$taxa)
plot(serie, type="b", pch=19, cex=.6, xlab="dia de producao", ylab="taxa de paragem (%)",
     main="Taxa de paragem diaria: limites da linha de base", ylim=c(0, 30))
abline(h=lim_base$LC, lty=1); abline(h=c(lim_base$LIC, lim_base$LSC), lty=2)
abline(v=nrow(dia_antes)+0.5, col="grey40", lty=3)
text(nrow(dia_antes)+2, 28, "intervencao", pos=4, cex=.8)

# ===================================================================================
# 3. LIMITES PROPRIOS DO PROCESSO MELHORADO
# ===================================================================================
# Recalculam-se os limites porque houve alteracao deliberada do processo: os limites
# antigos descrevem um processo que deixou de existir.

lim_pos <- limites_I(dia_depois$taxa)
unlist(lim_pos)      # LC = 5,68 %  LIC = 0  LSC = 16,57 %  MRbar = 4,10
# Nota: o LIC e truncado em zero, pelo que a carta e, na pratica, unilateral - o que e
# adequado a uma caracteristica do tipo "quanto menor, melhor".

sum(dia_depois$taxa > lim_pos$LSC | dia_depois$taxa < lim_pos$LIC)   # R1: 0
max(rle(dia_depois$taxa > lim_pos$LC)$lengths)                       # R2: 3 (limiar 9)
sum(abs(diff(dia_depois$taxa)) > lim_pos$LSC_MR)                     # carta MR: 0

par(mfrow=c(2,1), mar=c(4,4.5,3,1))
plot(dia_depois$taxa, type="b", pch=19, xlab="dia", ylab="taxa (%)",
     main="Carta I - taxa de paragem diaria (processo melhorado)", ylim=c(0,18))
abline(h=lim_pos$LC, lty=1); abline(h=c(lim_pos$LIC, lim_pos$LSC), lty=2)
plot(abs(diff(dia_depois$taxa)), type="b", pch=19, xlab="dia", ylab="amplitude movel",
     main="Carta MR", ylim=c(0,15))
abline(h=lim_pos$MRbar, lty=1); abline(h=lim_pos$LSC_MR, lty=2)
par(mfrow=c(1,1))

# ===================================================================================
# 4. CARTA I-MR SOBRE O LOGARITMO DA DURACAO
# ===================================================================================
# A duracao e fortemente assimetrica (ponto 5.4). Constroi-se a carta sobre o
# logaritmo e convertem-se os limites de volta a minutos, unidade que a equipa le.

lg      <- log(depois$duracao_min)
lim_log <- limites_I(lg)
exp(c(lim_log$LIC, lim_log$LC, lim_log$LSC))    # 1,5 · 11,8 · 95,3 minutos

max(depois$duracao_min)                          # 58,7 min -> nenhum ponto fora
sum(abs(diff(lg)) > lim_log$LSC_MR)              # 1 ponto na carta MR

plot(lg, type="b", pch=19, cex=.5, xlab="paragem (ordem cronologica)",
     ylab="log(duracao)", main="Carta I - logaritmo da duracao da paragem")
abline(h=lim_log$LC, lty=1); abline(h=c(lim_log$LIC, lim_log$LSC), lty=2)

# ===================================================================================
# 5. ESTRATIFICACAO POR TURNO (substitui a carta U)
# ===================================================================================

# 20 dias uteis, os tres turnos em todos eles
plan_turno <- c(Morning = 490*20, Afternoon = 490*20, Evening = 400*20)
por_turno <- function(d) {
  s <- tapply(d$duracao_min, d$turno, sum)
  round(100 * s[names(plan_turno)] / plan_turno, 2)
}
por_turno(depois)     # Manha 4,79  Tarde 4,94  Noite 7,67
# O diferencial do turno da noite mantem-se e transita para vigilancia no plano de
# controlo: nao foi objeto de intervencao na fase Improve.
