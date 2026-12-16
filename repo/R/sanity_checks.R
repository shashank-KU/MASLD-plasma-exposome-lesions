## Post-run verification of the annotation curation, the class pools and the
## headline numbers quoted in the manuscript. Run after rendering the Rmd, in the
## same session (or after loading its environment).
##
##   source("R/sanity_checks.R")
##
## Every check prints a tick or a cross; crosses print the value obtained.

suppressPackageStartupMessages({library(dplyr); library(stringr)})

chk <- function(cond, msg) cat(if (isTRUE(cond)) "✔" else "✖", msg, "\n")
num <- function(x, want, msg)
  cat(if (isTRUE(all.equal(x, want))) "✔" else paste0("✖ got ", x, " "), msg, "\n")
pk  <- function(x) str_extract(x, "\\d+$")

## ---- A. annotation curation -------------------------------------------------
cat("\n-- annotation --\n")
chk(!any(pk(annot$feature) %in% drop_peaks_r2), "removed features absent from the annotation")
chk(!any(pk(rownames(exp_mat)) %in% drop_peaks_r2), "removed features absent from the analysed matrix")

mv <- annot %>% filter(pk(feature) %in% moved_peaks)
chk(nrow(mv) == length(moved_peaks) && all(mv$layer == "Endogenous metabolite"),
    sprintf("%d reclassified features are in the endogenous layer", length(moved_peaks)))

rn  <- reannot_peaks %>%
  left_join(annot %>% transmute(peak = pk(feature), name_now = name), by = "peak")
bad <- rn %>% filter(is.na(name_now) | !startsWith(name_now, Actual_metabolite))
if (nrow(bad)) print(bad)
chk(nrow(bad) == 0, "all re-annotations and renames applied")

chk(nrow(annot %>% filter(layer %in% c("Endogenous metabolite", "Exposure")) %>%
           count(name) %>% filter(n > 1)) == 0, "no duplicate metabolite or exposure names")

n_expo <- sum(annot$layer == "Exposure" & annot$mode %in% c("continuous", "detection") &
                !startsWith(annot$name, "Σ"))
n_pool <- sum(annot$layer == "Exposure" & startsWith(annot$name, "Σ") & annot$mode == "continuous")
cat("  exposures analysed:", n_expo, "| exogenous class pools:", n_pool, "\n")

## ---- B. class pools ---------------------------------------------------------
cat("\n-- class pools --\n")
pm <- if (any(grepl("^POOL_", rownames(pool_mat)))) t(pool_mat) else pool_mat
xp <- if (any(grepl("^POOL_", rownames(exp_mat_full)))) t(exp_mat_full) else t(exp_mat_full)
rs <- intersect(rownames(pm), rownames(xp))
removed <- c(drop_features, annot$feature[pk(annot$feature) %in% moved_peaks])

pool_tab <- lapply(seq_len(nrow(pool_check)), function(k) {
  pc <- pool_check[k, ]; col <- paste0("POOL_", make.names(pc$pool))
  if (!col %in% colnames(pm)) return(NULL)
  kept <- intersect(setdiff(pc$members[[1]],
                            if (pc$class == "Exogenous") removed else drop_features),
                    colnames(xp))
  s <- rowSums(xp[rs, kept, drop = FALSE], na.rm = TRUE)
  p <- as.numeric(pm[rs, col])
  data.frame(pool = pc$pool, class = pc$class, n_after = length(kept),
             max_rel_diff = signif(max(abs(p - s) / pmax(abs(s), 1), na.rm = TRUE), 3),
             leftover = paste(intersect(kept, removed), collapse = "; "))
}) %>% bind_rows()
print(pool_tab, row.names = FALSE)
ex <- pool_tab %>% filter(class == "Exogenous")
chk(all(ex$max_rel_diff < 1e-6), "every exogenous pool equals the sum of its remaining members")
chk(all(ex$leftover == ""), "no exogenous pool retains a removed or reclassified feature")
cat("  (large max_rel_diff is expected for pools whose membership could not be\n",
    "  reproduced and for ratio pools; these are not analysed as sums)\n")

## ---- C. headline numbers ----------------------------------------------------
cat("\n-- results --\n")
cat("  joint model, features at FDR <0.10 by lesion:\n")
print(table(joint$lesion[joint$fdr < 0.10]))

sig <- qma_res %>% filter(fdr < 0.10, layer == "Exposure")
cat("  exposure features with any association:", n_distinct(sig$feature),
    "in", nrow(sig), "exposure-target pairs\n")

g <- ev_tab %>% filter(grade %in% c("A", "B", "C"))
cat("  graded associations:", nrow(g), "involving", n_distinct(g$name), "exposures\n")
print(table(ev_tab$grade))
cat("  grade A:", paste(sort(unique(ev_tab$name[ev_tab$grade == "A"])), collapse = ", "), "\n")
gA <- ev_tab %>% filter(grade == "A")
cat("  E-values (grade A):", sprintf("%.2f-%.2f", min(gA$E_point), max(gA$E_point)), "\n")

cat("\n  direction of exposure associations by target:\n")
sig %>% mutate(dir = ifelse(beta > 0, "positive", "inverse")) %>%
  count(short, dir) %>% tidyr::pivot_wider(names_from = dir, values_from = n, values_fill = 0) %>%
  print(n = Inf)
