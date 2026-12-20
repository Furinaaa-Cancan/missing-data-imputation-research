"""重跑默认正态插补实验。每个场景 150 次重复，生成与 R 样例同列名的 CSV。"""

import argparse
import json
import platform
from pathlib import Path

import numpy as np
import pandas as pd
import scipy
from scipy.stats import norm

from models import BETA, SCENARIOS, fit, generate, impute, interval, mask, pool


def compare(full, data, rng):
    y, x, z = (data[c].to_numpy() for c in ("y", "x", "z"))
    observed = ~np.isnan(x)
    completed = impute(data, rng)
    auxiliary = impute(data, rng, auxiliary=True)

    def pooled(xs):
        q, u = np.array([fit(y, draw, z) for draw in xs]).T
        return pool(q, u, len(y) - 3)

    def ordinary(xs, ys=y, zs=z):
        return interval(*fit(ys, xs, zs), len(xs) - 3)

    # 三个反例都使用与 mi 相同的一批插补值，分别只取一套、逐格平均、直接堆叠。
    m = len(completed)
    return {
        "full": ordinary(full.x.to_numpy()),
        "cca": ordinary(x[observed], y[observed], z[observed]),
        "mi": pooled(completed),
        "mi_aux": pooled(auxiliary),
        "single": ordinary(completed[0]),
        "average": ordinary(completed.mean(axis=0)),
        "stack": ordinary(completed.ravel(), np.tile(y, m), np.tile(z, m)),
    }


def simulate(reps, seed):
    rng = np.random.default_rng(seed)
    records = []
    for scenario in SCENARIOS:
        for i in range(1, reps + 1):
            full = generate(rng)
            data = mask(full, scenario, rng)
            missing = data.x.isna().mean()
            for method, row in compare(full, data, rng).items():
                records.append(
                    dict(
                        scenario=scenario,
                        replicate=i,
                        method=method,
                        **row,
                        missing_fraction=missing,
                    )
                )
    return pd.DataFrame(records)


def summarize(records):
    groups = []
    for (scenario, method), group in records.groupby(
        ["scenario", "method"], sort=False
    ):
        coverage = ((group.lo <= BETA) & (BETA <= group.hi)).mean()
        groups.append(
            dict(
                scenario=scenario,
                method=method,
                mean_est=group.est.mean(),
                bias_pct=100 * (group.est.mean() - BETA) / BETA,
                emp_se=group.est.std(),
                model_se=group.se.mean(),
                se_ratio=group.se.mean() / group.est.std(),
                coverage_pct=100 * coverage,
                coverage_mcse_pct=100 * np.sqrt(coverage * (1 - coverage) / len(group)),
                mean_fmi=group.fmi.mean(),
                mean_missing_fraction=group.missing_fraction.mean(),
                n_rep=len(group),
            )
        )
    return pd.DataFrame(groups)


def theory():
    gamma = np.array([0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7])
    ratio = np.sqrt((1 - gamma) / (1 + gamma))
    return pd.DataFrame(
        {
            "gamma_infinity": gamma,
            "reported_vs_true_SE": ratio,
            "approximate_coverage_pct": 100
            * (2 * norm.cdf(norm.ppf(0.975) * ratio) - 1),
        }
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reps", type=int, default=150)
    parser.add_argument("--seed", type=int, default=2026)
    parser.add_argument(
        "--output", type=Path, required=True, help="新目录，相对路径以当前工作目录为准"
    )
    args = parser.parse_args()
    if args.reps < 2 or args.seed < 0:
        parser.error("reps 必须至少为 2，seed 不能为负")
    if args.output.exists():
        parser.error("输出目录已存在，请换一个新目录")
    records = simulate(args.reps, args.seed)
    summary = summarize(records)
    args.output.mkdir(parents=True, exist_ok=False)
    records.to_csv(args.output / "replications.csv", index=False)
    summary.to_csv(args.output / "summary.csv", index=False)
    theory().to_csv(args.output / "single_imputation_theory.csv", index=False)
    metadata = dict(
        seed=args.seed,
        n_rep=args.reps,
        n_obs=500,
        m_imp=20,
        beta_x=BETA,
        python=platform.python_version(),
        numpy=np.__version__,
        scipy=scipy.__version__,
        pandas=pd.__version__,
    )
    (args.output / "metadata.json").write_text(
        json.dumps(metadata, indent=2) + "\n", encoding="utf-8"
    )
    print(
        summary[["scenario", "method", "mean_est", "coverage_pct"]]
        .round(4)
        .to_string(index=False)
    )


if __name__ == "__main__":
    main()
