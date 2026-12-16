# Annotation curation

Exogenous annotations were reviewed in two rounds by the laboratory that performed the measurements, before the final analysis. The pipeline applies the resulting decisions in the chunk that reads the exposomics file; features are matched by **peak number** (the digits at the end of the feature ID), so the corrections do not depend on how a feature is spelled in the input file.

## Decision rules

| Action | When |
|---|---|
| **Remove** | Analytical artefact or constant noise; isotope peak of another ion; in-source fragment of another compound; peak too small or poorly resolved to annotate even at MSI level 4 |
| **Reclassify to endogenous** | Feature re-identified as an endogenous metabolite, **or** indistinguishable by LC-HRMS from an isomer that is an abundant human metabolite |
| **Rename** | A better-supported alternative identity is available |
| **Confirm** | Identity upheld; an MSI level is recorded, with a note where uncertainty remains |

The isomer rule is deliberately conservative: co-eluting isomers sharing fragments cannot be separated, so a feature moves to the endogenous layer whenever one candidate identity is an abundant human metabolite — for example rhamnose, which cannot be separated from fucose, or petroselinic from oleic acid.

## Outcome

Of 83 features initially supplied as exposures:

- **13 removed** — 4 artefacts or noise, 2 isotope peaks, 2 in-source fragments (including a PFNA annotation that proved to be a PFOS fragment), 5 not annotatable.
- **13 reclassified as endogenous** — 6 in round 1 (including two androgen sulfates that had been annotated as plant and fungal compounds), 7 in round 2.
- **1 removed for insufficient confidence** — quinate, identified by retention time only (MSI level 4), which had carried interpretive weight in the results.
- **5 renamed**, remaining exposures.

56 exogenous chemicals are analysed.

## Class pools

The laboratory supplies summed signals for chemical classes but not their membership. Membership is recovered by **non-negative least squares** against the individual feature signals (members receive a coefficient of 1) and verified by reconstruction. Each verified pool is then re-summed without removed features (all pools) and without features reclassified as endogenous (exogenous pools only). Pools whose membership cannot be reproduced are not analysed. After curation the perfluorocarboxylate pool contains PFOA alone and is therefore not analysed separately, leaving seven exogenous class pools.

`R/sanity_checks.R` verifies that every analysed pool equals the exact sum of its remaining members.
