# 从逐次结果独立重算汇总表。可传入新生成的结果目录。
args <- commandArgs(trailingOnly = TRUE)
folder <- if (length(args)) args[1] else "04_simulations/results/example_150"
read_table <- function(name) read.csv(file.path(folder, name))
r <- read_table("replications.csv")
s <- read_table("summary.csv")
# CSV 核对不需要反序列化外部文件。当前教程的目标系数固定为 0.5。
beta <- 0.5
stopifnot(!anyDuplicated(r[c("scenario", "replicate", "method")]),
          !anyDuplicated(s[c("scenario", "method")]),
          nrow(s) == 21L, sum(s$n_rep) == nrow(r),
          setequal(s$scenario, c("MAR_Y", "MAR_A", "MNAR_X")),
          setequal(s$method, c("full", "cca", "mi", "mi_aux", "single", "average", "stack")),
          all(r$lo <= r$hi), all(r$se > 0))
for (i in seq_len(nrow(s))) {
  row <- s[i, ]
  g <- r[r$scenario == row$scenario & r$method == row$method, ]
  hit <- mean(g$lo <= beta & beta <= g$hi)
  values <- c(mean_est = mean(g$est), bias_pct = 100 * (mean(g$est) - beta) / beta,
              emp_se = sd(g$est), model_se = mean(g$se), se_ratio = mean(g$se) / sd(g$est),
              coverage_pct = 100 * hit, coverage_mcse_pct = 100 * sqrt(hit * (1 - hit) / nrow(g)),
              mean_missing_fraction = mean(g$missing_fraction))
  stopifnot(identical(sort(g$replicate), seq_len(row$n_rep)),
            isTRUE(all.equal(values, unlist(row[names(values)]), tolerance = 1e-9)))
  if (row$method %in% c("mi", "mi_aux")) {
    stopifnot(isTRUE(all.equal(mean(g$fmi), row$mean_fmi)))
  } else {
    stopifnot(all(is.na(g$fmi)), is.na(row$mean_fmi))
  }
}
cat(sprintf("Verified %d records in %d groups.\n", nrow(r), nrow(s)))
print(s[s$scenario == "MAR_Y", c("method", "mean_est", "se_ratio", "coverage_pct")], digits = 4)
