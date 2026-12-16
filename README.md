<div align="center">

# Plasma exposome and liver histology in MASLD

**Steatosis and fibrosis leave opposite imprints on the plasma exposome**
*A lesion-resolved analysis of a multicentre MASLD cohort*

[![CI](https://github.com/shashank-KU/MASLD-plasma-exposome-lesions/actions/workflows/check.yml/badge.svg)](https://github.com/shashank-KU/MASLD-plasma-exposome-lesions/actions/workflows/check.yml)
[![License: MIT](https://img.shields.io/badge/code-MIT-blue.svg)](LICENSE)
[![Docs: CC BY 4.0](https://img.shields.io/badge/docs-CC%20BY%204.0-lightgrey.svg)](https://creativecommons.org/licenses/by/4.0/)
[![R](https://img.shields.io/badge/R-%E2%89%A5%204.3-276DC3.svg?logo=r)](https://www.r-project.org/)
[![Data](https://img.shields.io/badge/participant%20data-not%20included-critical.svg)](data/README.md)

</div>

---

Analysis code for a study relating the **plasma exposome** — exogenous chemicals measured untargeted alongside the endogenous metabolome and lipidome — to **14 pre-specified histological target conditions** in people with MASLD from the European SLD Registry.

> [!IMPORTANT]
> This repository contains **no participant data**. See [`data/README.md`](data/README.md) for how the data can be requested from the registry.

## What the study found

| | |
|:--|:--|
| **Associations reverse across the severity gradient** | Every environmental exposure associated with steatosis was *higher* with grade (12 chemicals, including four PFAS). At advanced fibrosis and cirrhosis the pattern inverts, reaching 6 of 6 inverse associations at cirrhosis. |
| **Lesion resolution matters** | Only 24 of 105 fibrosis associations from single-lesion models survive adjustment for the other three lesions, against 182 of 240 for steatosis. Much of what single-lesion models call fibrosis is co-existing steatosis. |
| **Three associations survive every test** | CMPF and the linear and branched PFOS isomers, all inverse with fibrosis, consistent within centres, robust to confounding and replicated against non-invasive tests. |
| **Not a protective effect** | The inverse associations attenuate within persons and track compounds that share hepatic transport and clearance routes, pointing to altered handling by the diseased liver rather than lower exposure. |
| **No diagnostic value** | Exposome measurements added nothing to clinical variables and non-invasive tests at any target, although the endogenous metabolome and lipidome did. |

## Pipeline

```mermaid
flowchart TD
    A["Registry export<br/>clinical · histology · NITs"] --> C
    B["Plasma omics<br/>lipidome · metabolome · exposome"] --> C
    C["Sample QC and linkage<br/>biopsy ↔ nearest plasma sample, ≤180 d"] --> D

    D["Analysis sets<br/>histology 525 · never-scored 489 · longitudinal 292"] --> E
    C --> F["Annotation curation<br/>2 verification rounds · MSI levels"]
    F --> G["Class pools<br/>NNLS membership recovery · re-summed"]
    G --> E
    D --> E

    E["Joint lesion model<br/>all 4 lesions together · limma"] --> H
    E --> I["14 target conditions<br/>proportional-odds · logistic · BH FDR"]

    I --> J{"Robustness<br/>at 6 key targets"}
    J --> J1["within centres<br/>(Mundlak)"]
    J --> J2["confounder<br/>adjusted"]
    J --> J3["NIT replication<br/>(never-scored)"]
    J1 & J2 & J3 --> K["Grades A / B / C<br/>+ E-values"]

    H["Supporting analyses<br/>mixtures · modules · mediation<br/>imputation · within-person · prediction"] --> L
    K --> L["Figures · All_results.xlsx · Supplementary_Tables.xlsx"]

    style A fill:#eef2f7,stroke:#8aa0b8
    style B fill:#eef2f7,stroke:#8aa0b8
    style K fill:#e8f4ea,stroke:#6fa77e
    style L fill:#fdf2e3,stroke:#d4a356
```

## Study at a glance

| | |
|---|---|
| **Cohort** | European SLD Registry, 26 centres; MASLD referred for biopsy in secondary and tertiary care |
| **Samples** | 1,421 plasma samples / 1,074 participants → 1,391 / 1,052 after exclusions and QC |
| **Analysis sets** | Histology **525** (plasma ≤180 d from biopsy) · Never-scored **489** · Longitudinal **292** |
| **Layers** | 294 lipids · 267 endogenous metabolites (incl. 25 class pools) · **56 exogenous chemicals** in 9 origin groups + 7 class pools |
| **Targets** | 14 pre-specified target conditions, 6 designated key targets → [`docs/target_conditions.md`](docs/target_conditions.md) |
| **Primary model** | Joint lesion model: every feature on all four lesions simultaneously, adjusted for age, sex, BMI |
| **Sensitivity** | 90-day and 30-day biopsy windows · no normalisation · multiple imputation · centrally read biopsies · cirrhosis excluded |

## Repository layout

```
├── analysis/
│   └── exposome_masld.Rmd       # the complete pipeline → HTML + every figure and table
├── R/
│   ├── install_dependencies.R   # CRAN + Bioconductor
│   └── sanity_checks.R          # verifies annotation, pools and headline numbers after a run
├── config/
│   └── params.yml               # every analysis parameter, documented
├── docs/
│   ├── study_design.md          # populations, linkage rules, analysis sets, measurements
│   ├── target_conditions.md     # the 14 target conditions and the 6 key ones
│   ├── annotation.md            # curation rules, the isomer rule, class-pool reconstruction
│   └── robustness.md            # the A–C grading scheme and why some grades are unreachable
├── data/                        # empty by design → data/README.md
└── results/                     # written by the pipeline; not tracked
```

## Quick start

```bash
git clone https://github.com/shashank-KU/MASLD-plasma-exposome-lesions.git
cd MASLD-plasma-exposome-lesions
Rscript R/install_dependencies.R
```

Place the registry files under `data/` (layout in [`data/README.md`](data/README.md); sub-folders are searched recursively), then:

```r
rmarkdown::render("analysis/exposome_masld.Rmd",
                  params = list(data_dir = "data", out_dir = "results"))

source("R/sanity_checks.R")   # verify the run before using the numbers
```

Any parameter in [`config/params.yml`](config/params.yml) can be overridden at render time:

```r
# the 90-day sensitivity analysis, with a faster bootstrap
rmarkdown::render("analysis/exposome_masld.Rmd",
                  params = list(max_bx_blood_days = 90, n_boot = 500))
```

## Outputs

| File | Contents |
|---|---|
| `results/figures/Figure1–5.png` | Main manuscript figures |
| `results/figures/FigureS1–S18.png` | Supplementary figures |
| `results/tables/All_results.xlsx` | Every result table, one sheet per analysis, with internal feature IDs |
| `results/tables/Supplementary_Tables.xlsx` | Supplementary Tables S1–S10 as published, with public feature IDs |
| `results/KEEP_LOCAL_*.csv` | Participant-level selection lists — **never commit or share** |

<details>
<summary><b>Analysis details</b></summary>

### Lesion-resolved modelling
Each feature is regressed on steatosis, ballooning, lobular inflammation and fibrosis **simultaneously** (limma), plus age, sex and BMI, so every lesion estimate is adjusted for the other three. Single-lesion models are fitted alongside for comparison. FDR is controlled by Benjamini–Hochberg within layer × target.

### Normalisation
A per-sample size factor is the median log2 ratio of well-detected endogenous features to their cohort medians, computed per platform; exposures never contribute to it. Every association is also estimated without normalisation, and agreement between the two is reported.

### Robustness grading
Associations at the six key targets are graded **A** (within centres + confounders + NIT replication), **B** (within centres + one other) or **C**. E-values accompany each grade. Drug annotations are reported but not graded, being confounded by indication. See [`docs/robustness.md`](docs/robustness.md) for why steatosis and cirrhosis-augmented targets cannot reach grade A.

### Supporting analyses
Quantile g-computation mixtures by origin group · class-level enrichment (cameraPR + class scores) · co-abundance modules by dynamic tree cut · exploratory mediation by counterfactual g-computation with stratified bootstrap · E-values · Tobit multiple imputation of non-detects · between/within-person decomposition · elastic-net prediction with DeLong comparison.

</details>

<details>
<summary><b>Reproducibility</b></summary>

- **Deterministic** given the same inputs; bootstrap and cross-validation seeds are set in the Rmd.
- **Runtime** ≈ 2–4 h on 10 cores, dominated by the mediation bootstrap (`n_boot = 2000`) and elastic-net cross-validation. Reduce `n_boot` for a quick pass.
- **Memory** ≈ 16 GB.
- **Session information** is printed at the end of the rendered HTML.
- **Verification** — `R/sanity_checks.R` re-checks the curation decisions, confirms every class pool equals the exact sum of its remaining members, and prints the headline numbers quoted in the manuscript.
- **CI** — every push is checked for accidentally committed data files, participant identifiers and absolute local paths, and the R code is parsed.

</details>

<details>
<summary><b>Dependencies</b></summary>

R ≥ 4.3 with: `tidyverse`, `data.table`, `readxl`, `openxlsx`, `knitr`, `rmarkdown`, `kableExtra`, `patchwork`, `ggrepel`, `ggraph`, `igraph`, `matrixStats`, `nnls`, `ordinal`, `survival`, `glmnet`, `pROC`, `qgcomp`, `dynamicTreeCut`, `parallel`, and `limma` (Bioconductor).

</details>

## Data availability

Plasma omics data and histology are governed by the **European SLD Registry** and are available to researchers on application to the registry steering committee, subject to a data transfer agreement. Participant-level identifiers, including the sample identifiers excluded by the laboratory, are withheld from this repository.

## Related work

| Repository | Paper |
|---|---|
| [MASLD-plasma-bile-acids-fibrosis](https://github.com/shashank-KU/MASLD-plasma-bile-acids-fibrosis) | Plasma bile acids and fibrosis in the same cohort, with identical sample selection and linkage rules |

## Citation

If you use this code, please cite the paper and the software record — see [`CITATION.cff`](CITATION.cff).

## Licence

Code under the [MIT Licence](LICENSE); documentation in `docs/` under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Contact

Shashank Gupta · Örebro University, Sweden · [open an issue](https://github.com/shashank-KU/MASLD-plasma-exposome-lesions/issues)
