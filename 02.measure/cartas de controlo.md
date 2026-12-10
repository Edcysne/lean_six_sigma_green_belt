# Carta de Controlo Selecionada

## Carta I-MR

Monitoriza a duração individual de cada paragem, correspondendo cada ponto a uma
ocorrência isolada. A linha central da carta é o MTTR (15,15 minutos), pelo que a
observação das durações individuais traduz o comportamento do processo em torno
deste valor. Constitui a carta representativa da severidade das paragens.

Dada a assimetria acentuada da distribuição das durações, é necessário aplicar
uma transformação (logarítmica) antes da construção da carta. Sem esse
tratamento, o limite inferior assume valores negativos e é truncado a zero,
perdendo capacidade informativa.

Fontes de pesquisa:
- https://sixsigmastudyguide.com/i-mr-chart/ </br>
- https://support.minitab.com/pt-br/minitab/help-and-how-to/quality-and-process-improvement/control-charts/how-to/variables-charts-for-individuals/i-mr-chart/before-you-start/example/