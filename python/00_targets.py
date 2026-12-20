"""同一次拟合，分别回答系数和新样本误差两个问题。"""

import numpy as np

from models import design, generate, interval, regress

data = generate(np.random.default_rng(2026))
train, test = data.iloc[:350], data.iloc[350:]
coef, rss, cov, df = regress(design(train.x, train.z), train.y.to_numpy())
result = interval(coef[1], cov[1, 1] * rss / df, df)
print(f"beta = {result['est']:.4f}, 95% CI = [{result['lo']:.4f}, {result['hi']:.4f}]")

pred = design(test.x, test.z) @ coef
rmse = np.sqrt(np.mean((test.y - pred) ** 2))
assert len(pred) == 150 and np.isfinite(rmse)
print(f"Test RMSE = {rmse:.4f}")
