# 单套数据的普通推断，也用于展示其他方法的朴素推断问题。
naive <- function(fit) {
  est <- coef(fit)[["x"]]
  se <- sqrt(vcov(fit)["x", "x"])
  q <- qt(0.975, fit$df.residual)
  c(est = est, se = se, lo = est - q * se, hi = est + q * se)
}

rubin <- function(imp) {
  pl <- mice::pool(with(imp, lm(y ~ x + z)))
  s <- summary(pl, conf.int = TRUE)
  k <- s$term == "x"
  list(
    row = c(est = s$estimate[k], se = s$std.error[k],
            lo = s$conf.low[k], hi = s$conf.high[k]),
    fmi = pl$pooled$fmi[pl$pooled$term == "x"]
  )
}

# 独立理论示意，不将各场景 mice$fmi 代入作有效覆盖率预测。
# gamma_infinity = B/(U+B)；要求 proper、模型匹配、近似无偏正态等条件。
single_imputation_theory <- function() {
  gamma <- c(0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7)
  ratio <- sqrt((1 - gamma) / (1 + gamma))
  data.frame(
    gamma_infinity = gamma,
    reported_vs_true_SE = ratio,
    approximate_coverage_pct = 100 * (2 * pnorm(qnorm(0.975) * ratio) - 1)
  )
}
