# Estudo do Sistema de Medição: Análise de Concordância de Atributos

**Fase DMAIC:** Measure
**Objeto de estudo:** classificação da causa das paragens não planeadas da linha do A-Pillar
**Ferramentas:** Kappa de Cohen e Kappa de Fleiss (pacote `irr`, linguagem R)
**Scripts:** `01.cohens_kappa_analysis.r` · `02.fleiss_kappa_analysis.r`
**Dados:** `msa_kappa_analysis.xlsx`, folha *Dataset*

---

## 1. Enquadramento e propósito da análise

O estudo do sistema de medição constitui condição prévia de qualquer análise sustentada em
dados, uma vez que um sistema de medição pouco fiável inquina todas as conclusões que sobre
ele se venham a construir. No presente projeto, a variável de saída, o tempo de paragem não
planeada, é cronometrada automaticamente pelo sistema PLC da linha, pelo que a sua medição
não oferece dúvidas quanto à repetibilidade. A variabilidade do sistema de medição não reside,
portanto, no registo do tempo, mas na classificação da causa atribuída a cada ocorrência, tarefa
executada por operadores e, por isso, sujeita a interpretação.

Decorre desta constatação a opção metodológica adotada: o estudo do sistema de medição assume
neste projeto a forma de análise de concordância de atributos, e não a de um estudo de
repetibilidade e reprodutibilidade de variáveis. Trata-se de aferir se a informação sobre as
causas das paragens, aquela que as equipas de manutenção e de engenharia identificaram na Voz
do Cliente como sendo insuficiente, é efetivamente utilizável como base da fase Analyze.

## 2. Desenho experimental

O estudo foi construído sobre 60 casos de paragem, classificados por 5 avaliadores em 2
réplicas independentes, perfazendo 600 classificações. Os casos distribuem-se de forma
equilibrada por 12 categorias de causa, com 5 casos por categoria, o que elimina o
enviesamento decorrente de categorias sobre-representadas na amostra. A causa de referência de
cada caso, ou seja, o padrão contra o qual a exatidão é aferida, foi estabelecida por um painel
de Engenharia e Manutenção.

Os cinco avaliadores foram selecionados de modo a cobrir o gradiente de formação existente na
linha: dois Operadores (AV-1 e AV-2), dois Setters (AV-3 e AV-4) e o Production Leader (AV-5).
Esta composição não é acessória, na medida em que permite verificar se a fiabilidade da
classificação depende da função desempenhada e, por conseguinte, da formação recebida.

O plano de análise estabeleceu quatro níveis de avaliação e os respetivos critérios de
aceitação, apresentados no Quadro 1.

**Quadro 1 – Níveis de análise e critérios de aceitação**

| # | Nível | O que compara | Estatística | Critério |
|---|---|---|---|---|
| 1 | Repetibilidade (dentro do avaliador) | Réplica 1 vs. réplica 2 do mesmo avaliador | Kappa de Cohen | κ ≥ 0,75 |
| 2 | Exatidão (contra o padrão) | Cada avaliador vs. causa de referência | Kappa de Cohen | κ ≥ 0,75 e exatidão ≥ 90% |
| 3 | Reprodutibilidade global | Os 5 avaliadores em simultâneo | Kappa de Fleiss | κ ≥ 0,70 |
| 4 | Reprodutibilidade semi-global | 2 Setters e o Production Leader | Kappa de Fleiss | κ ≥ 0,70 |

A ordem de execução obedece a uma lógica própria. Começa-se pela repetibilidade, por ser a
condição mais elementar que se pode exigir a um sistema de classificação, a de que um avaliador
concorde consigo próprio perante o mesmo caso. Passa-se em seguida à exatidão, que informa se o
avaliador acerta e não apenas se é coerente, distinção necessária porque um avaliador pode ser
perfeitamente repetível e sistematicamente errado. Reserva-se o Kappa de Fleiss para o final,
enquanto indicador-resumo do sistema de medição no seu conjunto. A interpretação dos valores
obtidos segue a escala de Landis e Koch, reproduzida no Quadro 2.

**Quadro 2 – Escala de interpretação de Landis e Koch**

| Valor de κ | Interpretação |
|---|---|
| < 0,00 | Baixa concordância |
| 0,00 a 0,20 | Pouca concordância |
| 0,21 a 0,40 | Alguma concordância |
| 0,41 a 0,60 | Concordância moderada |
| 0,61 a 0,80 | Concordância substancial |
| 0,81 a 1,00 | Excelente concordância |

## 3. Resultados do Kappa de Cohen: repetibilidade e exatidão

O Quadro 3 sintetiza os resultados obtidos para cada um dos cinco avaliadores, apresentando o
Kappa de repetibilidade, o Kappa de exatidão e a taxa de acerto bruta contra a causa de
referência.

**Quadro 3 – Kappa de Cohen por avaliador**

| Avaliador | Função | κ Repetibilidade | κ Exatidão | Exatidão bruta | Casos certos nas 2 réplicas | Interpretação |
|---|---|---|---|---|---|---|
| AV-1 | Operador 1 | 0,408 | 0,409 | 45,8% | 26,7% | Concordância moderada |
| AV-2 | Operador 2 | 0,452 | 0,473 | 51,7% | 33,3% | Concordância moderada |
| AV-3 | Setter 1 | 0,526 | 0,555 | 59,2% | 40,0% | Concordância moderada |
| AV-4 | Setter 2 | 0,474 | 0,527 | 56,7% | 36,7% | Concordância moderada |
| AV-5 | Production Leader | 0,703 | 0,709 | 73,3% | 60,0% | Concordância substancial |

Todos os coeficientes apresentam significância estatística (p < 0,001), o que confirma que a
concordância observada não resulta do acaso. A leitura dos valores conduz, todavia, a três
constatações que importa explicitar.

**Nenhum avaliador cumpre o critério de aceitação.** O limiar de κ ≥ 0,75, adotado como
referência para dados de atributos, não é atingido por nenhum dos cinco avaliadores, nem em
repetibilidade nem em exatidão. O melhor desempenho registado, o do Production Leader com
κ = 0,703 e κ = 0,709, situa-se ainda assim abaixo do limiar. Quanto ao critério de exatidão
bruta de 90%, a distância é bastante mais acentuada: o valor mais elevado observado é de 73,3%
e o mais baixo de 45,8%, o que significa que o Operador 1 classifica incorretamente mais de
metade das paragens que lhe são apresentadas.

**A repetibilidade e a exatidão apresentam valores praticamente coincidentes.** Em todos os
avaliadores a diferença entre os dois coeficientes é inferior a 0,06, o que afasta a hipótese
de um enviesamento sistemático, isto é, de avaliadores internamente coerentes mas alinhados por
um critério errado. O que se observa é ruído aleatório e não desvio sistemático: os avaliadores
não erram de forma consistente, erram de forma imprevisível. Esta distinção é relevante porque
um enviesamento sistemático seria corrigível por recalibração da tabela de códigos, ao passo
que o ruído aleatório exige intervenção sobre o próprio método de classificação.

**Existe um gradiente inequívoco por função.** Os Operadores situam-se entre 0,408 e 0,473, os
Setters entre 0,474 e 0,555 e o Production Leader em 0,703. A ordenação acompanha exatamente o
nível de formação técnica associado a cada função, o que constitui evidência de que a
fiabilidade da classificação não é um atributo das pessoas, mas do grau de preparação que lhes
foi facultado para executar a tarefa. A coluna relativa aos casos corretamente classificados
nas duas réplicas torna esta leitura ainda mais evidente: apenas 26,7% dos casos apresentados ao
Operador 1 receberam a classificação correta em ambas as ocasiões, contra 60,0% no caso do
Production Leader.

## 4. Resultados do Kappa de Fleiss: reprodutibilidade

Enquanto o Kappa de Cohen avalia cada avaliador isoladamente, o Kappa de Fleiss avalia a
convergência do conjunto dos avaliadores, constituindo por isso o indicador-resumo do sistema
de medição. O Quadro 4 apresenta os resultados obtidos, tanto para o conjunto dos cinco
avaliadores como para o subconjunto formado pelos dois Setters e pelo Production Leader.

**Quadro 4 – Kappa de Fleiss por réplica e por conjunto de avaliadores**

| Réplica | κ Fleiss (5 avaliadores) | Interpretação | κ Fleiss (Setters e PL) | Interpretação |
|---|---|---|---|---|
| Réplica 1 | 0,333 | Alguma concordância | 0,381 | Alguma concordância |
| Réplica 2 | 0,309 | Alguma concordância | 0,350 | Alguma concordância |
| Conjunto | 0,321 | Alguma concordância | 0,367 | Alguma concordância |

Nenhum dos seis valores apurados se aproxima do critério de κ ≥ 0,70 estabelecido no plano de
análise. Mais significativo do que o incumprimento do critério é, porém, o facto de o Kappa de
Fleiss global (0,321) ser inferior ao Kappa de Cohen de qualquer um dos avaliadores tomado
individualmente. Daqui decorre que a discordância entre pessoas se acrescenta à inconsistência
de cada uma, degradando o desempenho do sistema para além do que a análise individual deixaria
antever. Um indicador complementar confirma a leitura: os cinco avaliadores atribuíram a mesma
causa em apenas 10,0% dos casos na réplica 1 e em 3,3% dos casos na réplica 2.

A restrição da análise aos três avaliadores com formação técnica mais elevada eleva o
coeficiente de 0,321 para 0,367, melhoria real mas manifestamente insuficiente para aproximar o
sistema do limiar de aceitação. Conclui-se que a seleção dos melhores avaliadores disponíveis
não resolve, por si só, o problema, o que reforça a natureza sistémica do diagnóstico.

## 5. Análise por categoria: a localização do problema

O detalhe por categoria disponibilizado pelo Kappa de Fleiss permite localizar com precisão as
fontes de ruído do sistema. O Quadro 5 apresenta os coeficientes por categoria, apurados sobre
o conjunto das duas réplicas e dos cinco avaliadores, ordenados por ordem decrescente de
concordância.

**Quadro 5 – Kappa de Fleiss por categoria de causa (conjunto das réplicas)**

| Categoria | κ Fleiss | Interpretação |
|---|---|---|
| ROBO_DE_DESCARGA_EM_FALHA | 0,486 | Concordância moderada |
| PALETE_CHEIA | 0,485 | Concordância moderada |
| FALHA_DE_SENSOR | 0,479 | Concordância moderada |
| ENCRAVAMENTO_DO_ALIMENTADOR | 0,436 | Concordância moderada |
| PECA_MAL_POSICIONADA | 0,435 | Concordância moderada |
| FALHA_DA_PINCA | 0,366 | Alguma concordância |
| PARAGEM_PARA_RETRABALHO | 0,348 | Alguma concordância |
| FALTA_DE_MATERIAL | 0,336 | Alguma concordância |
| SOBREAQUECIMENTO | 0,333 | Alguma concordância |
| FALHA_DO_TRANSFORMADOR | 0,237 | Alguma concordância |
| PECA_DANIFICADA | 0,223 | Alguma concordância |
| NAO_IDENTIFICADA | 0,072 | Pouca concordância |

A distribuição dos coeficientes revela um padrão coerente. As categorias mais bem classificadas
correspondem a ocorrências de diagnóstico visual imediato, cuja identificação não exige
interpretação técnica: a palete cheia, o robô de descarga em falha ou a falha de sensor
sinalizada pelo próprio sistema. No extremo oposto situam-se as categorias que requerem
inferência sobre a origem da avaria, como a falha do transformador (κ = 0,237) ou a peça
danificada (κ = 0,223), cuja atribuição pressupõe conhecimento que os avaliadores não possuem
de forma uniforme.

Merece registo autónomo o comportamento da categoria NAO_IDENTIFICADA, com κ = 0,072, valor que
a escala de Landis e Koch classifica como pouca concordância e que, na prática, é
estatisticamente indistinguível da atribuição aleatória. Esta categoria foi utilizada 132 vezes
nas 600 classificações realizadas, quando o padrão de referência a previa em apenas 50 casos,
ou seja, a sua utilização é 2,6 vezes superior à que os factos justificam. O que se observa é,
portanto, uma categoria-depósito, para a qual são remetidas as ocorrências que o avaliador não
sabe classificar, e que se converte na principal fonte de ruído do sistema. Cada uma destas
utilizações indevidas subtrai informação a uma categoria substantiva, distorcendo
simultaneamente a frequência de todas as restantes.

## 6. Conclusões

Os dois testes convergem para um diagnóstico único e inequívoco, que se sintetiza nos seguintes
pontos.

**Primeiro, o sistema de medição é inaceitável.** Nenhum dos cinco avaliadores atinge o critério
de κ ≥ 0,75, nem em repetibilidade nem em exatidão, e nenhum dos seis coeficientes de Fleiss
apurados se aproxima do critério de κ ≥ 0,70. O sistema é reprovado em todos os quatro níveis
de análise previstos no plano.

**Segundo, o problema é do sistema e não das pessoas.** Esta conclusão sustenta-se em três
evidências independentes. A ausência de enviesamento sistemático, comprovada pela coincidência
entre os coeficientes de repetibilidade e de exatidão, indica que os avaliadores não seguem um
critério errado, mas antes que não dispõem de critério algum suficientemente definido. O
gradiente por função demonstra que o desempenho acompanha o nível de formação recebida e não
características individuais. E o facto de o Kappa de Fleiss global ser inferior a qualquer
Kappa individual mostra que a ausência de um referencial partilhado degrada o desempenho
coletivo para além da limitação de cada avaliador. Mesmo o Production Leader, o classificador
mais fiável do conjunto, fica abaixo do limiar, pelo que não existe atualmente na linha nenhum
avaliador que possa servir de padrão operacional.

**Terceiro, os dados de classificação de causas não sustentam a fase Analyze.** Qualquer análise
que dependa do código de paragem atribuído, designadamente o gráfico de Pareto por causa, a
estratificação por código e os testes de hipóteses sobre a distribuição das causas, assenta
sobre uma variável cuja fiabilidade foi formalmente reprovada. Sublinhe-se que esta reserva não
se estende à duração das paragens, cronometrada automaticamente pelo PLC e, por isso, isenta da
variabilidade aqui documentada. A distinção é essencial: o *quando* e o *quanto tempo* são
fiáveis; o *porquê* não é.

## 7. Ação corretiva: um novo modelo de formação dos avaliadores

Estabelecido que a origem do problema reside no sistema e não nas pessoas, a ação corretiva não
pode consistir na substituição de avaliadores nem no reforço genérico da sensibilização das
equipas. Impõe-se, ao invés, **uma nova forma de treinar os avaliadores**, dado que as suas
avaliações se distinguem entre si a tal ponto que o sistema deixa de produzir informação
utilizável.

Para o efeito, será constituído um núcleo restrito de classificação, composto pelo **Production
Leader e por um Setter**, os quais serão formados pelas **equipas de Manutenção e de
Engenharia**. A escolha destas duas equipas como entidades formadoras decorre de serem elas que
detêm o conhecimento técnico sobre a origem das avarias e de terem sido elas a estabelecer a
causa de referência utilizada no presente estudo, sendo, portanto, as únicas em condições de
transmitir o critério que serve de padrão. A escolha destas duas funções como formandos assenta
nos resultados obtidos: são as que apresentam os coeficientes mais elevados, o que indica
tratar-se do ponto de partida com maior probabilidade de convergir para o limiar exigido após
formação dirigida.

Ao núcleo assim constituído caberá a responsabilidade de **executar estes testes com os dados
oficiais**, ou seja, de proceder à classificação das paragens efetivamente registadas pelo
sistema PLC, substituindo o modelo atual, em que a classificação é dispersa por todos os
operadores dos três turnos sem critério comum. A concentração da tarefa num número reduzido de
avaliadores formados pelas equipas que detêm o padrão é o que permite eliminar a dispersão
interpretativa documentada nos Quadros 3 e 4.

A formação deverá incidir prioritariamente sobre as categorias identificadas no Quadro 5 como
as de menor concordância, com particular ênfase na eliminação da utilização indevida da
categoria NAO_IDENTIFICADA, cuja função deve ser reservada às ocorrências efetivamente não
diagnosticáveis e não às que o avaliador não sabe classificar. Concluída a formação, o estudo de
concordância de atributos deverá ser repetido nos mesmos moldes, com os mesmos critérios de
aceitação, constituindo a obtenção de κ ≥ 0,75 em repetibilidade e em exatidão a condição de
validação do sistema de medição e, por conseguinte, a condição de utilização dos dados de
classificação de causas nas fases subsequentes do ciclo DMAIC.
