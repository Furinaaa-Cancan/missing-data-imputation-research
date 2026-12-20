"""按场景和重复编号配对，计算区间覆盖率差及其蒙特卡洛标准误。"""

import numpy as np
import pandas as pd

from models import BETA, EXAMPLE, SCENARIOS

runs = pd.read_csv(EXAMPLE / "replications.csv")
runs["covered"] = ((runs.lo <= BETA) & (BETA <= runs.hi)).astype(int)
paired = runs.pivot(index=["scenario", "replicate"], columns="method", values="covered")
assert set(paired.index.get_level_values("scenario")) == set(SCENARIOS)
print("scenario  mi_hits  single_hits  gap_pp  paired_mcse_pp")
for name, group in paired.groupby(level="scenario"):
    delta = group["mi"] - group["single"]
    assert len(delta) == 150 and delta.notna().all()
    gap = 100 * delta.mean()
    mcse = 100 * delta.std(ddof=1) / np.sqrt(len(delta))
    print(
        f"{name:8} {group.mi.sum():7} {group.single.sum():12} {gap:7.2f} {mcse:15.2f}"
    )
