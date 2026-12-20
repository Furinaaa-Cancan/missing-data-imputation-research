# 逐套拟合，分别核对组内方差、组间方差与总标准误。
for (module in c("config", "data_generation", "imputation", "inference")) {
  source(sprintf("04_simulations/code/%s.R", module))
}
set.seed(2026)
cfg <- default_config()
d <- add_missing(gen_data(cfg$n_obs, cfg$beta_x), "MAR_Y")
imp <- impute_datasets(d, cfg)$mi

fits <- with(imp, lm(y ~ x + z))$analyses
q <- vapply(fits, function(f) coef(f)[["x"]], numeric(1))
u <- vapply(fits, function(f) vcov(f)["x", "x"], numeric(1))
within_var <- mean(u)
between_var <- var(q)
total_se <- sqrt(within_var + (1 + 1 / length(q)) * between_var)
pooled <- rubin(imp)$row
stopifnot(isTRUE(all.equal(mean(q), pooled[["est"]])),
          isTRUE(all.equal(total_se, pooled[["se"]])))
print(round(c(estimate = mean(q), within_var = within_var,
              between_var = between_var, pooled_se = total_se), 6))
