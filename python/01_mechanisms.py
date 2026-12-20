"""使用相同的均匀随机数，对照三个场景中哪些 x 被遮住了。"""

import numpy as np

from models import SCENARIOS, generate, mask

full = generate(np.random.default_rng(2026))
print("scenario  missing_pct  observed_x  hidden_x")
for scenario in SCENARIOS:
    data = mask(full, scenario, np.random.default_rng(42))
    hidden = data.x.isna()
    assert 0 < hidden.sum() < len(full)
    assert data.loc[~hidden].equals(full.loc[~hidden])
    # 只有模拟时知道被遮蔽的真值。
    print(
        f"{scenario:8} {100 * hidden.mean():11.1f} {data.x.mean():11.4f} {full.x[hidden].mean():9.4f}"
    )
