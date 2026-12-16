# Data

**This directory is intentionally empty.** No participant data are distributed with this repository.

## Why

The study uses pseudonymised participant data from the European SLD Registry. The clinical tables contain free-text fields and centre identifiers, and the sample identifiers are participant-level pseudonyms. Redistribution is governed by the registry's data transfer agreement and by GDPR.

## Requesting access

Data are available to researchers on application to the European SLD Registry steering committee, subject to a data transfer agreement and approval of the analysis plan.

## Expected contents

With access granted, the pipeline expects the following under `data/` (sub-folders are searched recursively):

| File | Contents |
|---|---|
| `exposomics_revised.xlsx` | Exposomics feature table (features × samples) |
| `exposomics_revised_annotation.xlsx` | Feature annotation: name, formula, adduct, InChIKey, MSI level, class, subclass |
| `Lipidomics/*.xlsx` | Lipidomics feature table and annotation |
| `metabolomics*.xlsx` | Endogenous metabolite table and annotation |
| `<clinical export>.csv` | Registry clinical and histology export |
| `ELF_Score.csv` | ELF per study event |
| `Samples_to_keep.xlsx` | Curated list of profiled samples |

File names are resolved by the `f()` helper in the Rmd, which searches `data_dir` recursively, so exact sub-folder layout does not matter.

## Files the pipeline writes but never commits

The pipeline writes `KEEP_LOCAL_*.csv` files containing participant and sample identifiers used for internal checks. These are excluded by `.gitignore` and must never be committed or shared.
