# 两种插补模型；最终分析模型保持一致。
impute_datasets <- function(d, config) {
  list(
    mi = mice::mice(
      d[, c("y", "x", "z")], m = config$m_imp,
      method = config$imp_meth, maxit = config$maxit, printFlag = FALSE
    ),
    mi_aux = mice::mice(
      d, m = config$m_imp,
      method = config$imp_meth, maxit = config$maxit, printFlag = FALSE
    )
  )
}
