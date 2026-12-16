# Plasma exposome and liver histology in MASLD

Analysis code for the study *"Steatosis and fibrosis leave opposite imprints on the plasma exposome in MASLD: a lesion-resolved analysis of a multicentre MASLD cohort"*.

The repository contains the complete analysis pipeline, the study design and the pre-specified target-condition definitions. **It contains no participant data.** See [`data/README.md`](data/README.md) for how the data can be requested.

---

## Study at a glance

| | |
|---|---|
| **Cohort** | European SLD Registry (26 centres), participants with MASLD referred for liver biopsy |
| **Samples** | 1,421 plasma samples from 1,074 participants; 1,391 / 1,052 after exclusions and QC |
| **Analysis sets** | Histology set (525 participants, plasma drawn ≤180 days from biopsy) · Never-scored set (489) · Longitudinal set (292) |
| **Layers** | Lipidomics (294 lipids) · Endogenous metabolome (267, incl. 25 class pools) · Exposome (56 exogenous chemicals in 9 origin groups, plus 7 class pools) |
| **Target conditions** | 14 pre-specified histological targets; 6 designated key targets ([`docs/target_conditions.md`](docs/target_conditions.md)) |
| **Primary model** | Joint lesion model: every feature regressed on all four lesions simultaneously (limma), adjusted for age, sex and BMI |

## What the pipeline does

1. **Sample selection and linkage** — links each scored biopsy to the nearest profiled plasma sample, applies the 180-day window, and builds the three analysis sets ([`docs/study_design.md`](docs/study_design.md)).
2. **Annotation curation** — applies the two rounds of laboratory verification: removal of artefacts, isotope peaks and in-source fragments; reclassification of features indistinguishable from abundant endogenous metabolites; MSI confidence levels ([`docs/annotation.md`](docs/annotation.md)).
3. **Class-pool reconstruction** — recovers the membership of laboratory-supplied class sums by non-negative least squares and re-sums each pool from its remaining members.
4. **Lesion-resolved association testing** — joint lesion model, then proportional-odds and logistic models across the 14 target conditions, with BH FDR within layer × target.
5. **Robustness assessment** — within-centre (Mundlak) estimation, confounder-adjusted models, and replication against non-invasive tests in participants who contributed no histology; associations are graded A–C ([`docs/robustness.md`](docs/robustness.md)).
6. **Supporting analyses** — quantile g-computation mixtures, class-level enrichment, co-abundance modules, exploratory mediation, E-values, multiple imputation of non-detects, between/within-person decomposition, and elastic-net prediction with DeLong comparisons.
7. **Outputs** — all manuscript figures, `All_results.xlsx` (every result table) and `Supplementary_Tables.xlsx` (S1–S10).

## Repository layout

```
├── analysis/
│   └── exposome_masld.Rmd      # the complete analysis; renders to HTML + all outputs
├── R/
│   ├── sanity_checks.R         # post-run verification of annotation, pools and headline numbers
│   └── install_dependencies.R  # CRAN + Bioconductor packages
├── config/
│   └── params.yml              # analysis parameters, documented
├── docs/
│   ├── study_design.md         # populations, sample linkage, analysis sets
│   ├── target_conditions.md    # the 14 pre-specified target conditions
│   ├── annotation.md           # annotation curation rules and decisions
│   └── robustness.md           # the A–C grading scheme
├── data/                       # empty; see data/README.md
└── results/                    # written by the pipeline; not tracked
```

## Reproducing the analysis

```bash
git clone https://github.com/<user>/<repo>.git
cd <repo>
Rscript R/install_dependencies.R
```

Place the input files under `data/` (see [`data/README.md`](data/README.md)), then:

```r
rmarkdown::render("analysis/exposome_masld.Rmd",
                  params = list(data_dir = "data", out_dir = "results"))
```

Every parameter in `config/params.yml` can be overridden at render time. After rendering, verify the run:

```r
source("R/sanity_checks.R")
```

The analysis is deterministic given the same inputs: bootstrap and cross-validation seeds are set in the Rmd.

**Runtime** ≈ 2–4 h on 10 cores, dominated by the mediation bootstrap (`n_boot = 2000`) and the elastic-net cross-validation. Reduce `n_boot` for a faster pass.

## Data availability

No participant data are included. Plasma omics data and histology are governed by the European SLD Registry and are available to researchers on application to the registry steering committee, subject to a data transfer agreement. Participant-level identifiers, including the sample identifiers excluded by the laboratory, are withheld from this repository.

## Citation

See [`CITATION.cff`](CITATION.cff).

## Licence

Code is released under the MIT Licence ([`LICENSE`](LICENSE)). Documentation in `docs/` is released under CC BY 4.0.
