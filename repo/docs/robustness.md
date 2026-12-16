# Robustness assessment

Every exposure association reaching FDR <0.10 at one of the six [key targets](target_conditions.md#key-targets) is assessed against three criteria. Each requires the **same direction** as the primary estimate and **p <0.05**.

| Criterion | Test |
|---|---|
| **Within-centre consistency** | The within-centre coefficient of a Mundlak (within–between) decomposition, which separates the association within centres from the association across centre means. Detection-mode features use a centre fixed-effect model instead. |
| **Robustness to confounding** | A model further adjusted for centre, type 2 diabetes, alcohol intake and eGFR. |
| **Replication** | FDR <0.10 for the matching non-invasive test in the histology participants (CAP for steatosis; LSM for fibrosis and MASH targets) **and** p <0.05 with the same direction in participants who contributed no histology. |

## Grades

| Grade | Meaning |
|---|---|
| **A** | All three criteria met. Described as *robust* in the manuscript. |
| **B** | Consistent within centres and one other criterion met. |
| **C** | Neither, or not consistent within centres. |
| *(not graded)* | Associations of features annotated as drugs, which are confounded by indication. |

## Interpretation notes

- Targets that include clinically cirrhotic participants are **not eligible for replication**, because those participants form the replication set. Associations at those targets can therefore reach grade B at best.
- No exposure was associated with CAP, so **steatosis associations cannot meet the replication criterion**. This reflects the properties of CAP as a replication test as much as the exposures, and steatosis associations are likewise capped at grade B.
- Grades are reported alongside **E-values** for the point estimate and the confidence limit nearest the null, which quantify how strong an unmeasured confounder would have to be to explain the association away.
