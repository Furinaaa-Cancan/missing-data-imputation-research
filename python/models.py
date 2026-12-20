"""六节练习共用的数据生成、线性回归和多重插补。只处理 x 一列缺失。"""

from pathlib import Path

import numpy as np
import pandas as pd
from scipy.special import expit
from scipy.stats import t

EXAMPLE = Path(__file__).resolve().parents[1] / "04_simulations/results/example_150"
SCENARIOS = {"MAR_Y": ("y", 1.0), "MAR_A": ("a", 1.5), "MNAR_X": ("x", 1.5)}
BETA = 0.5


def generate(rng, n=500):
    """与 R 的 gen_data 使用相同的方程，随机数流独立。"""
    z = rng.normal(size=n)
    x = 0.5 * z + rng.normal(scale=np.sqrt(0.75), size=n)
    y = BETA * x + 0.5 * z + rng.normal(size=n)
    a = 0.5 * x + 0.5 * y + rng.normal(scale=0.5, size=n)
    return pd.DataFrame({"y": y, "x": x, "z": z, "a": a})


def mask(full, scenario, rng):
    column, slope = SCENARIOS[scenario]
    data = full.copy()
    missing = rng.random(len(data)) < expit(-0.6 + slope * data[column])
    data.loc[missing, "x"] = np.nan
    return data


def design(*columns):
    return np.column_stack((np.ones(len(columns[0])), *columns))


def regress(matrix, outcome):
    """QR 分解得到最小二乘系数、残差平方和与 (X'X) 的逆。"""
    df = len(matrix) - matrix.shape[1]
    if df <= 0 or np.linalg.matrix_rank(matrix) < matrix.shape[1]:
        raise ValueError("回归要求有足够的观测行和满秩的设计矩阵")
    q, r = np.linalg.qr(matrix, mode="reduced")
    coef = np.linalg.solve(r, q.T @ outcome)
    residual = outcome - matrix @ coef
    r_inv = np.linalg.inv(r)
    return coef, residual @ residual, r_inv @ r_inv.T, df


def fit(y, x, z):
    """给定一套完整数据，返回 x 的系数及估计方差。"""
    coef, rss, cov, df = regress(design(x, z), y)
    return coef[1], (rss / df) * cov[1, 1]


def interval(estimate, variance, df, fmi=np.nan):
    se = np.sqrt(variance)
    radius = t.ppf(0.975, df) * se
    return dict(
        est=estimate, se=se, lo=estimate - radius, hi=estimate + radius, fmi=fmi
    )


def impute(data, rng, m=20, auxiliary=False):
    """生成 m 套 x。每行表示一套插补，保留原本可见的取值。"""
    predictors = ["y", "z", "a"] if auxiliary else ["y", "z"]
    matrix = design(*(data[col].to_numpy() for col in predictors))
    x = data["x"].to_numpy()
    observed = np.isfinite(x)
    coef, rss, cov, df = regress(matrix[observed], x[observed])

    # 先抽取模型参数，再加入每个缺失位置的残差。仅预测条件均值会漏掉不确定性。
    sigma = np.sqrt(rss / rng.chisquare(df, size=(m, 1)))
    perturbation = rng.normal(size=(m, len(coef))) @ np.linalg.cholesky(cov).T
    draws = coef + sigma * perturbation
    means = draws @ matrix[~observed].T
    completed = np.tile(x, (m, 1))
    completed[:, ~observed] = means + sigma * rng.normal(size=means.shape)
    return completed


def pool(estimates, variances, df_complete):
    """Rubin 总方差与 Barnard–Rubin 小样本自由度。"""
    m = len(estimates)
    if m < 2 or m != len(variances):
        raise ValueError("至少需要两套配对的系数和方差")
    within = np.mean(variances)
    between = np.var(estimates, ddof=1)
    total = within + (1 + 1 / m) * between
    fraction = (1 + 1 / m) * between / total
    df_obs = (1 - fraction) * df_complete * (df_complete + 1) / (df_complete + 3)
    df = 1 / (1 / df_obs + fraction**2 / (m - 1))
    fmi = fraction + (1 - fraction) * 2 / (df + 3)
    return interval(np.mean(estimates), total, df, fmi)
