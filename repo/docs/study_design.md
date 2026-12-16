# Study design

## Cohort

Participants with MASLD enrolled in the **European SLD Registry** (26 centres), referred for liver biopsy at secondary and tertiary care centres. Plasma was profiled in 1,421 samples from 1,074 participants; 1,391 samples from 1,052 participants remained after registry exclusions, non-steatotic diagnoses, positive HBsAg or anti-HCV, one post-bariatric-surgery sample, and sample quality control.

## Linking histology to plasma

Histology scores are recorded on the biopsy-visit record, which is not always the record carrying the profiled plasma sample. For participants without a scored record on a profiled sample, the scored record is linked to that participant's profiled sample closest in time. The sample date is the blood-sample date, or the visit date when the blood date is missing or more than `blood_date_max_diff` days away.

## Analysis sets

| Set | Definition | Size |
|---|---|---|
| **Histology** | Complete steatosis, ballooning, lobular inflammation and fibrosis scores; age and sex recorded; plasma drawn within `max_bx_blood_days` (180) of biopsy | 525 participants |
| **Histology, sensitivity** | As above at 90 and 30 days | 500 / 435 |
| **Never-scored** | No histological score anywhere in the registry; used for replication against non-invasive tests | 489 participants, 639 samples |
| **Augmented** | Never-scored participants with clinically diagnosed cirrhosis, coded as F4 and added to three targets | +139 |
| **Longitudinal** | Participants with repeat profiled samples; used for between- vs within-person decomposition | 292 participants, 631 samples (228 with repeat LSM) |

BMI is completed from weight and height where missing, and is not required for set membership; BMI-adjusted models are complete-case. Participants with **any** histological score in the registry are never assigned to the never-scored set, so no participant of known stage can enter the augmented targets as a clinically defined F4 case.

## Measurements

All three layers were measured in every sample, from a single plasma extraction:

- **Metabolomics / exposomics** — Waters ACQUITY Premier UPLC with Xevo G3 QTOF, negative ESI.
- **Lipidomics** — Agilent 1290 Infinity II with 6545 QTOF.
- Processing in MZmine; internal-standard normalisation by retention-time window; features retained at RSD <30% in pooled QC samples.

Features detected in ≥70% of samples are analysed as continuous (half-minimum imputation, log2, standardised, winsorised at ±4 SD); 10–70% as detected / not detected; below 10% not analysed.

## Per-sample normalisation

A sample's size factor is the median log2 ratio of its well-detected endogenous features to their cohort medians, computed separately per platform. Exposures never contribute to the size factor. All associations are also estimated without normalisation; associations present in both are described as robust to normalisation.

## Statistical approach

- **Primary:** joint lesion model — each feature regressed on all four lesions simultaneously plus age, sex and BMI (limma), so each lesion's estimate is adjusted for the other three.
- **Target conditions:** proportional-odds (ordinal) and logistic (binary) models across the 14 targets; BH FDR within layer × target.
- **Robustness:** see [robustness.md](robustness.md).
- **Supporting:** quantile g-computation mixtures by origin group, class-level enrichment, co-abundance modules, exploratory mediation by counterfactual g-computation, E-values, multiple imputation of non-detects, between/within-person decomposition, elastic-net prediction with DeLong comparison.
