# 单次实验：原有数据生成方式与七种方法不变。
one_rep <- function(i, mech, config) {
  full <- gen_data(config$n_obs, config$beta_x)
  d <- add_missing(full, mech)
  imputations <- impute_datasets(d, config)
  imp <- imputations$mi
  mi <- rubin(imp)
  mi_aux <- rubin(imputations$mi_aux)

  avg <- d
  avg$x <- rowMeans(sapply(seq_len(config$m_imp), function(j) mice::complete(imp, j)$x))
  out <- rbind(
    full = naive(lm(y ~ x + z, data = full)),
    cca = naive(lm(y ~ x + z, data = d)),
    mi = mi$row,
    mi_aux = mi_aux$row,
    single = naive(lm(y ~ x + z, data = mice::complete(imp, 1))),
    average = naive(lm(y ~ x + z, data = avg)),
    stack = naive(lm(y ~ x + z, data = mice::complete(imp, "long")))
  )
  if (any(!is.finite(out)) || any(out[, "se"] <= 0)) {
    stop("场景 ", mech, " 的第 ", i, " 次模拟产生无效估计。")
  }
  list(out = out, fmi = c(mi = mi$fmi, mi_aux = mi_aux$fmi),
       miss = mean(is.na(d$x)), events = lapply(imputations, function(x) x$loggedEvents))
}

summarise_reps <- function(reps, beta_x) {
  arr <- simplify2array(lapply(reps, function(r) r$out))
  est <- arr[, "est", ]
  se <- arr[, "se", ]
  coverage <- rowMeans(arr[, "lo", ] <= beta_x & arr[, "hi", ] >= beta_x)
  data.frame(
    method = rownames(est),
    mean_est = rowMeans(est),
    bias_pct = 100 * (rowMeans(est) - beta_x) / beta_x,
    emp_se = apply(est, 1, sd),
    model_se = rowMeans(se),
    se_ratio = rowMeans(se) / apply(est, 1, sd),
    coverage_pct = 100 * coverage,
    coverage_mcse_pct = 100 * sqrt(coverage * (1 - coverage) / length(reps)),
    row.names = NULL
  )
}

run_simulations <- function(config, verbose = TRUE) {
  validate_config(config)
  RNGkind("L'Ecuyer-CMRG")
  set.seed(config$seed)
  summaries <- records <- events <- list()
  for (mech in config$mechanisms) {
    if (verbose) cat(sprintf("运行 %s：%d 次重复，%d 套插补\n", mech, config$n_rep, config$m_imp))
    reps <- parallel::mclapply(seq_len(config$n_rep), one_rep,
                              mech = mech, config = config, mc.cores = config$n_cores)
    failed <- which(vapply(reps, inherits, logical(1), "try-error"))
    if (length(failed)) stop("模拟失败，场景：", mech, "；重复序号：", paste(failed, collapse = ", "))

    summary <- summarise_reps(reps, config$beta_x)
    mean_fmi <- rowMeans(vapply(reps, function(x) x$fmi, numeric(2)))
    summary$mean_fmi <- unname(mean_fmi[summary$method])
    summary$mean_missing_fraction <- mean(vapply(reps, function(x) x$miss, numeric(1)))
    summary$n_rep <- config$n_rep
    summaries[[mech]] <- data.frame(scenario = mech, summary)
    records[[mech]] <- do.call(rbind, lapply(seq_along(reps), function(i) {
      r <- reps[[i]]
      data.frame(scenario = mech, replicate = i, method = rownames(r$out),
                 as.data.frame(r$out), fmi = unname(r$fmi[rownames(r$out)]),
                 missing_fraction = r$miss, row.names = NULL)
    }))
    for (i in seq_along(reps)) {
      for (model in names(reps[[i]]$events)) {
        event <- reps[[i]]$events[[model]]
        if (!is.null(event) && nrow(event)) {
          events[[length(events) + 1L]] <- data.frame(
            scenario = mech, replicate = i, imputation_model = model, event
          )
        }
      }
    }
    if (verbose) {
      display <- summary[, c("method", "mean_est", "emp_se", "model_se", "coverage_pct")]
      display[-1] <- lapply(display[-1], round, digits = 3)
      print(display, row.names = FALSE)
    }
  }
  list(summary = do.call(rbind, summaries), replications = do.call(rbind, records),
       events = if (length(events)) do.call(rbind, events) else NULL)
}

write_results <- function(result, config, output_dir, project_dir, started_at) {
  if (file.exists(output_dir)) stop("输出路径已存在，请选择新目录：", output_dir)
  if (!dir.create(output_dir, recursive = TRUE)) stop("无法创建输出目录：", output_dir)
  write.csv(result$summary, file.path(output_dir, "summary.csv"), row.names = FALSE, na = "")
  write.csv(result$replications, file.path(output_dir, "replications.csv"), row.names = FALSE, na = "")
  write.csv(single_imputation_theory(), file.path(output_dir, "single_imputation_theory.csv"), row.names = FALSE)
  if (!is.null(result$events)) {
    write.csv(result$events, file.path(output_dir, "imputation_events.csv"), row.names = FALSE)
    warning("mice 记录了插补事件，请检查 imputation_events.csv。", call. = FALSE)
  }
  source_paths <- c("sim_mi_vs_single.R", "04_simulations/code/data_generation.R", "04_simulations/code/imputation.R",
                    "04_simulations/code/inference.R", "04_simulations/code/config.R", "04_simulations/code/simulation.R")
  hashes <- tools::md5sum(file.path(project_dir, source_paths))
  names(hashes) <- source_paths
  metadata <- list(
    config = config, started_at = started_at, finished_at = Sys.time(),
    rng = RNGkind(), R_version = R.version.string,
    mice_version = as.character(utils::packageVersion("mice")),
    source_md5 = hashes, logged_event_count = if (is.null(result$events)) 0L else nrow(result$events)
  )
  saveRDS(metadata, file.path(output_dir, "metadata.rds"))
  writeLines(capture.output(str(metadata)), file.path(output_dir, "metadata.txt"))
  writeLines(capture.output(utils::sessionInfo()), file.path(output_dir, "session_info.txt"))
  invisible(output_dir)
}
