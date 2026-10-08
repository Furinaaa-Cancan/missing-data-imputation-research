# 数据生成与缺失过程。
gen_data <- function(n, beta_x) {
  z <- rnorm(n)
  x <- 0.5 * z + rnorm(n, sd = sqrt(0.75))
  y <- beta_x * x + 0.5 * z + rnorm(n)
  a <- 0.5 * x + 0.5 * y + rnorm(n, sd = 0.5)
  data.frame(y, x, z, a)
}

add_missing <- function(d, mech) {
  # MAR_A 相对于包含 A 的信息是 MAR；忽略 A 后通常不可忽略。
  lp <- switch(mech,
    MAR_Y = -0.6 + 1.0 * d$y,
    MAR_A = -0.6 + 1.5 * d$a,
    MNAR_X = -0.6 + 1.5 * d$x,
    stop("未知缺失场景：", mech)
  )
  d$x[runif(nrow(d)) < plogis(lp)] <- NA
  d
}
