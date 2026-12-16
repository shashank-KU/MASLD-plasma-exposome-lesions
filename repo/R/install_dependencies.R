## Dependencies for the plasma exposome / MASLD histology analysis.
## Usage: Rscript R/install_dependencies.R

cran <- c("tidyverse", "data.table", "readxl", "openxlsx", "knitr", "rmarkdown",
          "kableExtra", "patchwork", "ggrepel", "ggraph", "igraph", "matrixStats",
          "nnls", "ordinal", "survival", "glmnet", "pROC", "qgcomp",
          "dynamicTreeCut", "parallel")
bioc <- c("limma")

missing_cran <- setdiff(cran, rownames(installed.packages()))
if (length(missing_cran)) install.packages(missing_cran, repos = "https://cloud.r-project.org")

if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager", repos = "https://cloud.r-project.org")
missing_bioc <- setdiff(bioc, rownames(installed.packages()))
if (length(missing_bioc)) BiocManager::install(missing_bioc, ask = FALSE, update = FALSE)

still_missing <- setdiff(c(cran, bioc), rownames(installed.packages()))
if (length(still_missing)) {
  stop("Could not install: ", paste(still_missing, collapse = ", "))
} else {
  cat("All dependencies available.\n"); print(R.version.string)
}
