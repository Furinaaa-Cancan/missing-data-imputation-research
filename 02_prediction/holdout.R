# 预测练习：测试集的 y 只用于最后打分。不使用依赖 y 生成的辅助变量 a。
source("04_simulations/code/data_generation.R")
set.seed(2026)
d <- gen_data(1000, 0.5)[c("x", "z", "y")]
# 本节单独构造由可见 z 决定的缺失过程，区别于第 04 课的三个推断场景。
d$x[runif(nrow(d)) < plogis(-0.6 + d$z)] <- NA
train <- d[1:700, ]
test <- d[701:1000, c("x", "z")]
fill <- median(train$x, na.rm = TRUE)

# 把同一条训练规则应用到两边，不使用测试集重新计算中位数。
prepare <- function(data, value) {
  data$missing_x <- as.integer(is.na(data$x))
  data$x[is.na(data$x)] <- value
  data
}
train <- prepare(train, fill)
test <- prepare(test, fill)
models <- list(z_only = lm(y ~ z, train),
               median = lm(y ~ x + z, train),
               median_flag = lm(y ~ x + z + missing_x, train))
pred <- vapply(models, predict, numeric(nrow(test)), newdata = test)
stopifnot(all(is.finite(pred)), !"y" %in% names(test))
truth <- d$y[701:1000]
print(round(sqrt(colMeans((pred - truth)^2)), 4))
