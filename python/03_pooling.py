"""逐套拟合并手算标准误，核对封装的 Rubin 合并函数。"""

import numpy as np

from models import fit, generate, impute, mask, pool

rng = np.random.default_rng(2026)
data = mask(generate(rng), "MAR_Y", rng)
completed = impute(data, rng, m=20)
q, u = np.array([fit(data.y.to_numpy(), x, data.z.to_numpy()) for x in completed]).T
within = u.mean()
between = q.var(ddof=1)
total_se = np.sqrt(within + (1 + 1 / len(q)) * between)
pooled = pool(q, u, len(data) - 3)
np.testing.assert_allclose([pooled["est"], pooled["se"]], [q.mean(), total_se])
print(
    f"estimate = {q.mean():.6f}, within_var = {within:.6f}, between_var = {between:.6f}"
)
print(f"pooled_se = {total_se:.6f}, 95% CI = [{pooled['lo']:.6f}, {pooled['hi']:.6f}]")
