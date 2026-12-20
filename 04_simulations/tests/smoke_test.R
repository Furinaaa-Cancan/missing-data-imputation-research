# 有界的端到端检查，临时输出只保存在系统临时目录。
file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
script_path <- gsub("~+~", " ", sub("^--file=", "", file_arg), fixed = TRUE)
project_dir <- dirname(dirname(dirname(normalizePath(script_path, mustWork = TRUE))))
for (path in c("04_simulations/code/config.R", "04_simulations/code/data_generation.R",
               "04_simulations/code/imputation.R", "04_simulations/code/inference.R", "04_simulations/code/simulation.R")) {
  source(file.path(project_dir, path), encoding = "UTF-8")
}
if (!requireNamespace("mice", quietly = TRUE)) stop("测试需要 mice。")

local({
  config <- default_config()
  config$n_obs <- 120L
  config$m_imp <- 3L
  config$n_rep <- 3L
  config$maxit <- 2L
  config$n_cores <- 1L
  validate_config(config)
  invalid <- config
  invalid$n_rep <- 1L
  stopifnot(inherits(try(validate_config(invalid), silent = TRUE), "try-error"))

  set.seed(17)
  full <- gen_data(config$n_obs, config$beta_x)
  d <- add_missing(full, "MAR_Y")
  stopifnot(identical(d[c("y", "z", "a")], full[c("y", "z", "a")]))
  imp <- impute_datasets(d, config)$mi
  for (j in seq_len(config$m_imp)) {
    completed <- mice::complete(imp, j)
    stopifnot(!anyNA(completed),
              identical(completed$x[!is.na(d$x)], d$x[!is.na(d$x)]))
  }

  # 独立计算均值及 Rubin 方差，核对实际 pool 输出。
  fits <- with(imp, lm(y ~ x + z))$analyses
  estimates <- vapply(fits, function(f) coef(f)[["x"]], numeric(1))
  variances <- vapply(fits, function(f) vcov(f)["x", "x"], numeric(1))
  pooled <- rubin(imp)$row
  expected_variance <- mean(variances) + (1 + 1 / config$m_imp) * var(estimates)
  stopifnot(isTRUE(all.equal(unname(pooled["est"]), mean(estimates))),
            isTRUE(all.equal(unname(pooled["se"]^2), expected_variance)))

  result <- run_simulations(config, verbose = FALSE)
  stopifnot(nrow(result$summary) == 21L,
            nrow(result$replications) == 63L,
            all(is.finite(result$replications$est)),
            all(result$replications$lo < result$replications$hi))
  for (i in seq_len(nrow(result$summary))) {
    s <- result$summary[i, ]
    r <- subset(result$replications, scenario == s$scenario & method == s$method)
    coverage <- 100 * mean(r$lo <= config$beta_x & r$hi >= config$beta_x)
    stopifnot(isTRUE(all.equal(s$coverage_pct, coverage)),
              isTRUE(all.equal(s$mean_est, mean(r$est))),
              isTRUE(all.equal(s$emp_se, sd(r$est))))
  }
  stopifnot(all(is.na(subset(result$summary, !method %in% c("mi", "mi_aux"))$mean_fmi)),
            all(is.finite(subset(result$summary, method %in% c("mi", "mi_aux"))$mean_fmi)))

  output_dir <- tempfile("mi-smoke-")
  on.exit(unlink(output_dir, recursive = TRUE), add = TRUE)
  write_results(result, config, output_dir, project_dir, Sys.time())
  summary <- read.csv(file.path(output_dir, "summary.csv"))
  metadata <- readRDS(file.path(output_dir, "metadata.rds"))
  stopifnot(nrow(summary) == 21L, identical(metadata$config, config),
            length(metadata$source_md5) == 6L,
            file.exists(file.path(output_dir, "single_imputation_theory.csv")),
            inherits(try(write_results(result, config, output_dir, project_dir, Sys.time()),
                         silent = TRUE), "try-error"))
  cat("通过：观测值保留、Rubin 方差核对、三场景七方法、汇总重算、结果导出及防覆盖。\n")
})
