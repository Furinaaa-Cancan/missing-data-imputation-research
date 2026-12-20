# 三个场景用同一张完整表和同一组均匀随机数，便于观察缺失位置的变化。
source("04_simulations/code/data_generation.R")
set.seed(2026)
full <- gen_data(500, 0.5)
compare <- function(mechanism) {
  set.seed(42)
  d <- add_missing(full, mechanism)
  missing <- is.na(d$x)
  stopifnot(identical(full[!missing, ], d[!missing, ]))
  # full$x 在真实问题中无法全部看到，这里仅用于事后核对。
  data.frame(scenario = mechanism, missing_pct = 100 * mean(missing),
             observed_x = mean(d$x, na.rm = TRUE), hidden_x = mean(full$x[missing]))
}
print(do.call(rbind, lapply(c("MAR_Y", "MAR_A", "MNAR_X"), compare)), digits = 4)
