"""用 R 参照值与已发布的理论表交叉检查 Python 实现。"""

import unittest

import numpy as np
import pandas as pd

from models import EXAMPLE, SCENARIOS, generate, impute, mask, pool
from sim_mi_vs_single import theory


class ModelTests(unittest.TestCase):
    def test_observed_values(self):
        rng = np.random.default_rng(2026)
        full = generate(rng)
        for scenario in SCENARIOS:
            data = mask(full, scenario, rng)
            observed = data.x.notna().to_numpy()
            for auxiliary in (False, True):
                draws = impute(data, rng, auxiliary=auxiliary)
                self.assertEqual(draws.shape, (20, len(data)))
                self.assertTrue(np.isfinite(draws).all())
                self.assertTrue(
                    (draws[:, observed] == full.x.to_numpy()[observed]).all()
                )
                self.assertTrue(np.any(draws[0, ~observed] != draws[1, ~observed]))

    def test_rubin_reference(self):
        # R 4.4.2, mice 3.19.0:
        # p <- mice::pool.scalar(c(.3,.5,.7), c(.01,.02,.03), n=500, k=3)
        # p$qbar + qt(c(.025,.975), p$df) * sqrt(p$t)
        result = pool([0.3, 0.5, 0.7], [0.01, 0.02, 0.03], 497)
        np.testing.assert_allclose(
            [
                result["est"],
                result["se"] ** 2,
                result["lo"],
                result["hi"],
                result["fmi"],
            ],
            [
                0.5,
                0.07333333333333332,
                -0.2785286715988746,
                1.2785286715988742,
                0.8089492649738039,
            ],
            rtol=1e-9,
        )

    def test_theory_table(self):
        reference = pd.read_csv(EXAMPLE / "single_imputation_theory.csv")
        np.testing.assert_allclose(
            theory().to_numpy(), reference.to_numpy(), rtol=1e-10
        )


if __name__ == "__main__":
    unittest.main()
