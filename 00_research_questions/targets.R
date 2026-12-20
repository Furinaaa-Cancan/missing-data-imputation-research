# 从仓库根目录运行。一个数据集，两种评分标准。
source("04_simulations/code/data_generation.R")
set.seed(2026)
d <- gen_data(n = 500, beta_x = 0.5)
train <- d[1:350, ]
test <- d[351:500, ]
fit <- lm(y ~ x + z, data = train)

# 推断关心系数及其区间。只有模拟时才知道真值。
ci <- confint(fit, "x")
print(round(c(beta = coef(fit)[["x"]], lower = ci[1], upper = ci[2]), 4))

# 预测关心新个体的误差。先预测，后取出测试标签打分。
pred <- predict(fit, newdata = test[c("x", "z")])
rmse <- sqrt(mean((test$y - pred)^2))
cat(sprintf("Test RMSE = %.4f\n", rmse))
stopifnot(length(pred) == 150L, is.finite(rmse))
