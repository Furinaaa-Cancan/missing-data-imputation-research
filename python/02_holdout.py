"""仅在训练集拟合中位数。测试集的 y 只在最后评分时使用。"""

import numpy as np
from scipy.special import expit

from models import design, generate

rng = np.random.default_rng(2026)
data = generate(rng, 1000)[["x", "z", "y"]]
data.loc[rng.random(len(data)) < expit(-0.6 + data.z), "x"] = np.nan
train = data.iloc[:700].copy()
test = data.iloc[700:][["x", "z"]].copy()
fill = train.x.median()
for part in (train, test):
    part["missing_x"] = part.x.isna().astype(int)
    part["x"] = part.x.fillna(fill)

models = {"z_only": ["z"], "median": ["x", "z"], "median_flag": ["x", "z", "missing_x"]}
predictions = {}
for name, cols in models.items():
    matrix = design(*(train[c] for c in cols))
    coef = np.linalg.lstsq(matrix, train.y, rcond=None)[0]
    predictions[name] = design(*(test[c] for c in cols)) @ coef

truth = data.y.iloc[700:].to_numpy()
for name, pred in predictions.items():
    assert len(pred) == 300 and np.isfinite(pred).all()
    print(f"{name}: RMSE = {np.sqrt(np.mean((pred - truth) ** 2)):.4f}")
