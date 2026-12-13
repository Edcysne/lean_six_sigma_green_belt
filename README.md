# 🟢 Lean Six Sigma Green Belt - Reducing Unplanned Downtime on a Spot-Welding Line

A Six Sigma **Green Belt** certification project, completed with **CLT Valuebased Services**,
that applies the full **DMAIC** cycle (Define → Measure → Analyze → Improve → Control) to
the unplanned stops of an automotive **A-Pillar welding line** at **BENTELER Palmela**, a manufacturing
company that produces for **Volkswagen Autoeuropa**.

Every statistical step is scripted in **R**: attribute agreement analysis (Cohen's and
Fleiss' kappa), Pareto analysis, non-parametric hypothesis tests, before/after effect
verification and I-MR control charts.

**Result:** the unplanned stop rate fell from **11.10% to 5.68%** of planned time
(**-48.8%**), the short-term sigma level rose from **2.72 to 3.08**, and the estimated
annual savings are **€75,026**. That is 81% of the 60% reduction set in the Project Charter.

> **All datasets in this repository are simulated** for this case study. They are based
> on how the line really works, but they are not real BENTELER production records. The
> stop records, team-leader names and cost figures are illustrative.
>
> The project documents are written in **Portuguese**, so folder and file names,
> chart titles and code comments are in Portuguese.

---

## Table of Contents

- [Business Problem](#business-problem)
- [DMAIC Roadmap](#dmaic-roadmap)
- [Tools](#tools)
- [The Project, Phase by Phase](#the-project-phase-by-phase)
- [Results](#results)
- [Repository Structure](#repository-structure)
- [References & Credits](#references--credits)

---

## Business Problem

The line welds the A-Pillar of a passenger car in six process steps. Each stop is logged
automatically by the line's PLC; the operator only classifies its cause.

In the first 27 weeks of 2026 the line lost about **20,250 minutes** to unplanned stops,
an average of **150 min/day** (50 min per shift). This is about 11.6% of the planned working
time.

**Goal (Project Charter):** cut unplanned downtime by **60%**, from 150 to 60 min/day.
This means raising the short-term sigma level from 2.69 to 3.18.

The cost of poor quality (COPQ) is estimated at **€153,660/year**:

| Component | Type | €/year |
|-----------|------|-------:|
| Idle labour during stops | soft | 31,340 |
| Material of lost parts | soft | 90,000 |
| Overtime to recover lost production | hard | 32,320 |
| **Total** | | **153,660** |

---

## DMAIC Roadmap

| Phase | Weeks (2026) | What was done | Main output |
|-------|--------------|---------------|-------------|
| **Define** | 1-27 (historical data) | Project Charter, IPO model, VoC → CTQ, COPQ | Problem statement, baseline and goal |
| **Measure** | - | PLC dataset, measurement system analysis (kappa) | Validated cause classification |
| **Analyze** | 29-38 | New data collection, Pareto, Ishikawa, cause-and-effect matrix, hypothesis tests | Confirmed root causes |
| **Improve** | 39-42 | Solution selection matrix, action plan, pilot | Six actions on the thermal front |
| **Pilot** | 43-46 | Post-intervention data collection, effect verification | -48.8% unplanned stop rate |
| **Control** | after week 46 | I-MR control charts, control plan | Reaction triggers and owners |

![IPO model of the welding line](01.define/ipo_soldadura.png)

---

## Tools

| Purpose | Tool |
|---------|------|
| Statistical analysis | **R** - `readxl`, `irr`, `tidyr`, `qcc`, `nortest`, `e1071`, `FSA` |
| Datasets, Project Charter, sigma calculator | **Excel** |
| IPO model and Ishikawa diagrams | **draw.io** |
| Report and presentation | **Word** and **PowerPoint** (exported to PDF) |

---

## The Project, Phase by Phase

### Define
The problem was framed with a **Project Charter**: scope, team, Y, goal, sigma levels,
COPQ, savings and schedule. Supporting documents:

- an **IPO model** of the 6 process steps plus the stop-logging step;
- the **Voice of the Customer** translated into **CTQs**;
- a **COPQ** breakdown;
- a **sigma calculator** for yield, DPMO and sigma level.

The Y of the project is *unplanned downtime (min/day)*.

### Measure
[`dataset_plc.xlsx`](02.measure/dataset_plc.xlsx) holds **1,338 unplanned stops** (weeks
1-27, 135 working days × 3 shifts). Of its 10 fields, 6 come straight from the PLC. The
**stop cause** is the only one classified by a person, so it was the field to validate.

An **attribute agreement analysis** checked that classification:

| | Study 1 | Study 2 (after training) |
|---|---|---|
| Design | 60 cases × 5 raters × 2 replicas | 55 cases × 5 raters × 2 replicas |
| Fleiss' kappa, all raters (criterion ≥ 0.70) | 0.321 | **0.730** |
| Fleiss' kappa, Setters + Production Leader | 0.367 | 0.746 |
| Decision | Not acceptable | **Acceptable** |

Study 1 failed. The `NAO_IDENTIFICADA` ("not identified") category scored only 0.072, and
no rater met the Cohen's kappa criterion of 0.75.

The corrective actions were to remove that category (11 categories remain) and to train a
core group of classifiers. Then the study was repeated.

Details: [`conclusion.md`](02.measure/01.r_scripts/01.cohen_fleis_kappa/conclusion.md).

### Analyze
With the measurement system validated, a **second dataset** was collected:
[`dataset_plc_final.xlsx`](03.analyze/dataset_plc_final.xlsx), weeks 29-38 (15 Jul-15 Sep
2026). It has **422 stops** and **6,683.1 minutes lost** out of 60,230 planned, a stop rate
of **11.10%**. This became the validated baseline, and the 60% goal now corresponds to
**4.44%**.

- **Pareto:** three causes hold **70.4%** of lost time: overheating (33.5%), transformer
  failure (23.3%) and rework stops (13.6%). Six stop codes reach 85.0%. Spot welding
  (step 3) alone is 62.6%.
- **Ishikawa and cause-and-effect matrix:** the top inputs are the *transformer cooling
  water* and *welding tip wear*. Both point to one mechanism: the thermal balance of the
  welding gun and transformer.
- **Hypothesis tests:** stop duration is strongly right-skewed (Anderson-Darling
  A² = 24.311, skewness 2.216), so the tests used are non-parametric.

| Null hypothesis | Test | Result | p-value | Decision (α = 0.05) |
|-----------------|------|--------|--------:|---------------------|
| Stop duration is equal in the 3 shifts | Kruskal-Wallis | H = 0.669 | 0.716 | Not rejected |
| Stop frequency per planned time is equal in the 3 shifts | Chi-square (goodness of fit) | χ² = 19.910 | < 0.0001 | Rejected |
| Stop duration is equal across the 3 vital causes | Kruskal-Wallis + Dunn (Bonferroni) | H = 14.100 | 0.00087 | Rejected |
| Cause distribution is independent of the shift | Chi-square (independence) | χ² = 2.897 | 0.822 | Not rejected |

The night shift loses **14.99%** of its planned time, against 9.35% (morning) and 9.63%
(afternoon). The difference is in how often the line stops, not in how long each stop lasts.

![Pareto of lost time by stop code](03.analyze/01.r_scripts/01.paretos/images_new/01.pareto_subcode_duration.png)

![Ishikawa diagram of the vital stop codes](03.analyze/diagrama_ishikawa_02_codigos.png)

### Improve
A **solution selection matrix** scored seven alternatives on effect, cost, time and risk.
Four were kept; replacing the transformer and moving rework off-line were among those
excluded. They were turned into **six actions**:

1. Install a coolant flow alarm (thermal front, step 3 - Maintenance)
2. Weekly check and cleaning routine of the cooling circuit (thermal front - Maintenance)
3. Scheduled welding tip dressing by spot count (tip wear, step 3 - Production)
4. Transformer temperature logging (thermal front - Engineering; also the monitoring tool for Control)
5. Standardised inspection acceptance criterion (inspection, step 5 - Engineering)
6. Extended preventive routine for the remaining equipment (Maintenance)

The actions cost **€3,900 one-off + €4,400/year**. They were implemented in week 41,
followed by a stabilisation week (42, not measured). A **4-week pilot** was then measured:
[`dataset_plc_pos_intervencao.xlsx`](04.improve/dataset_plc_pos_intervencao.xlsx), weeks
43-46, 104 stops, 1,567.2 of 27,600 planned minutes.

Effect verification
([`01.effect_verification.r`](04.improve/01.r_scripts/01.verificacao_efeito/01.effect_verification.r)):

- **Stop rate:** 11.10% → **5.68%** (-48.8%); two-proportion test p < 2.2e-16.
- **Stop frequency:** 7.01 → 3.77 stops per 1,000 planned minutes (-46.2%); Poisson rate
  ratio 0.538, 95% CI [0.430; 0.668].
- **Stop duration:** unchanged; Wilcoxon-Mann-Whitney p = 0.850, median 12.1 vs 12.4 min.

The improvement came from **fewer stops, not shorter ones**.

### Control
A **P chart** on the share of lost minutes was tested and rejected. Lost minutes are not
independent trials, because a 40-minute stop produces 40 correlated minutes. The data are
about five times more dispersed than the binomial model assumes (Laney σz ≈ 5.2-5.8).

**I-MR charts** were used instead
([`01.control_charts.r`](05.control/01.r_scripts/01.cartas_controlo/01.control_charts.r)):

| Chart | Plotted point | Centre line | Limits | Result |
|-------|---------------|-------------|--------|--------|
| I - daily stop rate | production day (20 points) | 5.68% | 0% - 16.57% | no point out |
| MR - daily stop rate | moving range (19) | 4.10 pp | UCL 13.38 pp | no point out |
| I - log of stop duration | single stop (104) | 11.8 min | 1.5 - 95.3 min | max observed 58.7 min |

The **control plan** links each signal to an owner and a deadline:

| Signal | Owner | Response |
|--------|-------|----------|
| Daily stop rate out of control | Process owner | Analyses the cause within 24 h |
| A stop longer than 95.3 min | Shift lead | Calls maintenance immediately |
| Rate by shift | Process owner | Compares the shifts monthly |
| Cause classification | Engineering | Re-assesses rater agreement every six months |

---

## Results

| Indicator | Define (estimate) | Analyze (baseline) | Pilot (after) | Target |
|-----------|------------------:|-------------------:|--------------:|-------:|
| Downtime (min/day) | 150.0 | 148.5 | **78.4** | 59.4 |
| Unplanned stop rate | 11.63% | 11.10% | **5.68%** | 4.44% |
| Yield | 88.37% | 88.90% | **94.32%** | 95.56% |
| DPMO | 116,279 | 110,960 | **56,783** | 44,384 |
| Short-term sigma level | 2.69 | 2.72 | **3.08** | 3.20 |
| Reduction vs. baseline | - | - | **48.8%** | 60.0% |
| Estimated annual savings | - | - | **€75,026** | €92,196 |

The Define estimate uses the net planned time of 1,290 min/day. The other columns use the
nominal shift time (490 + 490 + 400 min), so the target was restated on the 11.10% baseline.

The savings split into **€15,781 hard** (overtime) and **€59,245 soft** (recovered capacity,
valued in labour and material).

**Open points and future work:**

- **Night shift:** it still has the highest stop rate (7.67% vs. 4.79% and 4.94%). It was
  not part of the intervention.
- **Sustainability:** follow the stop rate in the coming months to confirm the gain holds.
- **Welding parameters:** test current, time and force, and record the station of origin
  in the PLC.

---

## Repository Structure

```
01.define/
  ├─ 01.project_charter/   Official charter (.xlsx/.pdf), explanatory note, sigma calculator
  ├─ 02.anexos/            Report annexes: charter, sigma report, COPQ and VoC exports
  ├─ VOC.docx, CTQ.docx, COPQ.docx (+ COPQ.pdf)
  └─ ipo_soldadura.drawio / .png         IPO model of the welding line
02.measure/
  ├─ dataset_plc.xlsx                    1,338 stops, weeks 1-27
  ├─ msa_kappa_analysis.xlsx             MSA study 1 (60 cases)
  ├─ msa_kappa_analysis_final.xlsx       MSA study 2 (55 cases, after training)
  ├─ 01.r_scripts/01.cohen_fleis_kappa/  Cohen's and Fleiss' kappa scripts + conclusion.md
  ├─ cartas de controlo.md               Notes on control chart selection
  └─ Landis-and-Koch-Kappas-Benchmark-Scale.png, cartas_controlo_exemplo.png
03.analyze/
  ├─ dataset_plc_old.xlsx                Copy of the Measure dataset (weeks 1-27)
  ├─ dataset_plc_final.xlsx              422 stops, weeks 29-38 (validated baseline)
  ├─ diagrama_ishikawa_01_etapas.*       Ishikawa by process step
  ├─ diagrama_ishikawa_02_codigos.*      Ishikawa of the vital stop codes
  └─ 01.r_scripts/
       ├─ 01.paretos/                    Pareto scripts + charts (images_old, images_new)
       └─ 02.testes_hipoteses/           Hypothesis tests + histogram and Q-Q plot
04.improve/
  ├─ dataset_plc_pos_intervencao.xlsx    104 stops, weeks 43-46 (pilot)
  └─ 01.r_scripts/01.verificacao_efeito/ Effect verification script + before/after bar chart
05.control/
  └─ 01.r_scripts/01.cartas_controlo/    I-MR control charts script
clt_relatorio_projeto_final_oficial.pdf / .docx   Final report (83 pages)
apresentacao_green_belt_oficial.pdf               Final presentation (20 slides)
```

**Where to start:** the [final report](clt_relatorio_projeto_final_oficial.pdf) tells the
whole story, and the [presentation](apresentacao_green_belt_oficial.pdf) summarises it.

All PLC datasets share the same layout. The **`Dataset`** sheet has one row per stop and a
header in row 4: ID, week, date, shift, start/end time, duration, equipment, process step,
stop code, team leader and planned shift time. The **`Plano de análise`** sheet is the
analysis plan for that dataset.

---

## References & Credits

The full bibliography is in the final report. Key sources:

- McCarty, T. et al. (2004) *The Six Sigma Black Belt Handbook*. McGraw-Hill.
- Montgomery, D. C. (2013) *Introduction to Statistical Quality Control*, 7th ed. Wiley.
- Automotive Industry Action Group (2010) *Measurement Systems Analysis: Reference Manual*, 4th ed.
- Landis, J. R. and Koch, G. G. (1977) The Measurement of Observer Agreement for
  Categorical Data. *Biometrics*, 33 (1), 159-174.
- Dunn, O. J. (1964) Multiple Comparisons Using Rank Sums. *Technometrics*, 6 (3), 241-252.
- Harry, M. and Schroeder, R. (2000) *Six Sigma: The Breakthrough Management Strategy*.
  Currency/Doubleday.

Thanks to **Professor Carlos Neves** (Master Black Belt), who supervised the project, and
to **CLT Valuebased Services** for the Green Belt training and methodological framework.