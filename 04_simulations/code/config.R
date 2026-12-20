# 统一实验参数。命令行可覆盖 n_rep、n_cores 和输出目录。
default_config <- function() {
  list(
    n_obs = 500L, m_imp = 20L, n_rep = 2000L, beta_x = 0.5,
    imp_meth = "norm", maxit = 5L, n_cores = 2L, seed = 2026L,
    mechanisms = c("MAR_Y", "MAR_A", "MNAR_X")
  )
}

validate_config <- function(config) {
  minima <- c(n_obs = 20, m_imp = 2, n_rep = 2, maxit = 1, n_cores = 1, seed = 0)
  for (key in names(minima)) {
    value <- config[[key]]
    if (!is.numeric(value) || length(value) != 1L || !is.finite(value) ||
        value != floor(value) || value < minima[[key]] || value > .Machine$integer.max) {
      stop(key, " 必须是 >= ", minima[[key]], " 的整数。")
    }
  }
  if (!is.numeric(config$beta_x) || length(config$beta_x) != 1L ||
      !is.finite(config$beta_x) || config$beta_x == 0) {
    stop("本实验使用相对偏倚，beta_x 必须是有限非零值。")
  }
  if (length(config$imp_meth) != 1L || !config$imp_meth %in% c("norm", "pmm")) {
    stop("本实验支持 imp_meth = 'norm' 或 'pmm'。")
  }
  if (!length(config$mechanisms) || anyDuplicated(config$mechanisms) ||
      any(!config$mechanisms %in% c("MAR_Y", "MAR_A", "MNAR_X"))) {
    stop("缺失场景必须是 MAR_Y、MAR_A、MNAR_X 的非空、不重复子集。")
  }
  if (.Platform$OS.type == "windows" && config$n_cores > 1L) {
    stop("当前并行实现使用 mclapply；Windows 请设置 --cores=1。")
  }
  invisible(config)
}
