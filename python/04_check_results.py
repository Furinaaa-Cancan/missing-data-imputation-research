"""从逐次记录核对 R 或 Python 生成的 21 组汇总结果。"""

import argparse
from pathlib import Path

import numpy as np
import pandas as pd

from models import BETA, EXAMPLE, SCENARIOS

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("folder", type=Path, nargs="?", default=EXAMPLE)
folder = parser.parse_args().folder
runs = pd.read_csv(folder / "replications.csv")
summary = pd.read_csv(folder / "summary.csv")
methods = {"full", "cca", "mi", "mi_aux", "single", "average", "stack"}
assert len(summary) == len(SCENARIOS) * len(methods)
assert set(summary.scenario) == set(SCENARIOS) and set(summary.method) == methods
assert not summary.duplicated(["scenario", "method"]).any()
assert summary.n_rep.sum() == len(runs)
assert (runs.se > 0).all() and (runs.lo <= runs.hi).all()

for row in summary.itertuples():
    group = runs[(runs.scenario == row.scenario) & (runs.method == row.method)]
    np.testing.assert_array_equal(np.sort(group.replicate), np.arange(1, row.n_rep + 1))
    est, se, lo, hi = group[["est", "se", "lo", "hi"]].to_numpy().T
    coverage = np.mean((lo <= BETA) & (BETA <= hi))
    values = [
        est.mean(),
        100 * (est.mean() - BETA) / BETA,
        est.std(ddof=1),
        se.mean(),
        se.mean() / est.std(ddof=1),
        100 * coverage,
        100 * np.sqrt(coverage * (1 - coverage) / len(est)),
        group.missing_fraction.mean(),
    ]
    expected = [
        row.mean_est,
        row.bias_pct,
        row.emp_se,
        row.model_se,
        row.se_ratio,
        row.coverage_pct,
        row.coverage_mcse_pct,
        row.mean_missing_fraction,
    ]
    np.testing.assert_allclose(values, expected, atol=1e-9, rtol=1e-9)
    if row.method in ("mi", "mi_aux"):
        assert group.fmi.notna().all()
        np.testing.assert_allclose(group.fmi.mean(), row.mean_fmi)
    else:
        assert group.fmi.isna().all() and pd.isna(row.mean_fmi)

print(f"Verified {len(runs)} records in {len(summary)} groups.")
print(
    summary.loc[
        summary.scenario == "MAR_Y", ["method", "mean_est", "se_ratio", "coverage_pct"]
    ].round(4)
)
