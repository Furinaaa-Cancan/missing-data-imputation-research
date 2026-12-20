# 复核“区间覆盖率有差异”这句话。按场景和重复编号配对，避免把同一次模拟当独立样本。
r <- read.csv("04_simulations/results/example_150/replications.csv")
hit <- function(method_name) {
  rows <- r[r$method == method_name, ]
  data.frame(scenario = rows$scenario, replicate = rows$replicate,
             covered = as.integer(rows$lo <= 0.5 & 0.5 <= rows$hi))
}
paired <- merge(hit("mi"), hit("single"), by = c("scenario", "replicate"),
                suffixes = c("_mi", "_single"))
stopifnot(nrow(paired) == 450, !anyDuplicated(paired[c("scenario", "replicate")]))
compare <- function(g) {
  delta <- g$covered_mi - g$covered_single
  c(n = nrow(g), mi_hits = sum(g$covered_mi), single_hits = sum(g$covered_single),
    gap_pp = mean(delta) * 100, paired_mcse_pp = sd(delta) * 100 / sqrt(length(delta)))
}
print(round(t(vapply(split(paired, paired$scenario), compare, numeric(5))), 2))
