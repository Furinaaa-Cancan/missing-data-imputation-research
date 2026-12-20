<h1 align="center">用 R 学缺失数据分析</h1>

<p align="center">六节中文实操课，从处理缺失特征到验证置信区间。</p>

<p align="center">
  <a href="https://github.com/Furinaaa-Cancan/missing-data-imputation-research/actions/workflows/lessons.yml"><img alt="六节课的 CI 状态" src="https://github.com/Furinaaa-Cancan/missing-data-imputation-research/actions/workflows/lessons.yml/badge.svg?branch=main"></a>
  <a href="https://amices.org/mice/reference/mice.html"><img alt="R 和 mice" src="https://img.shields.io/badge/R-mice-276DC3"></a>
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/License-MIT-08786F"></a>
</p>

## 跑通第一个例子

只需安装 R。在仓库根目录打开终端，运行下面的命令。脚本会自动生成数据，无需安装额外的包。

```sh
Rscript --vanilla 00_research_questions/targets.R
```

你会看到两组数字。先看回归系数的区间是否包含真值 **0.5**，再看测试集的预测误差 **RMSE**。这两个问题分别对应后面的推断课和预测课。

## 课程地图

点击课名读讲解，点击文件名看代码。每节课都可以独立运行。

| 课程 | 动手做什么 | R 脚本 |
| :--- | :--- | :--- |
| [00　研究目标](00_research_questions/README.md) | 用同一个模型估计系数、预测新样本 | [`targets.R`](00_research_questions/targets.R) |
| [01　缺失机制](01_foundations/README.md) | 固定完整数据，改变哪些值更容易缺失 | [`mechanisms.R`](01_foundations/mechanisms.R) |
| [02　样本外预测](02_prediction/README.md) | 只用训练集确定插补规则，比较测试误差 | [`holdout.R`](02_prediction/holdout.R) |
| [03　多重插补](03_inference/README.md) | 手算 20 套插补结果的合并标准误 | [`pooling.R`](03_inference/pooling.R) |
| [04　重复模拟](04_simulations/README.md) | 从逐次记录重算偏倚、标准误和覆盖率 | [`check_results.R`](04_simulations/check_results.R) |
| [05　证据核对](05_references/README.md) | 配对比较两种方法，估计模拟误差 | [`check_claim.R`](05_references/check_claim.R) |

> [!TIP]
> 只想学预测，可以先读 **00 → 01 → 02**。想理解置信区间为什么会过窄，可以沿 **00 → 01 → 03 → 04 → 05** 阅读。只有第 03 课和重新生成模拟数据需要安装 `mice`。

## 系数差不多，区间为什么差这么多？

让特征 `x` 的缺失概率取决于已观测的结局 `y`，重复模拟 150 次。单次插补和多重插补得到的平均系数分别为 **0.5047** 和 **0.5065**，都接近真值 0.5。再看各自的 95% 置信区间有多少次包含真值。

![七种方法的区间覆盖率。多重插补 95.3%，单次插补 79.3%，虚线为名义覆盖率 95%。](assets/coverage.svg)

单次插补只命中 **119 次**，多重插补命中 **143 次**。单次插补平均报告的标准误为 0.0520，小于重复模拟中系数的经验标准差 0.0791。它低估了估计量的波动，区间也就容易过窄。

这张图只展示 `MAR_Y` 场景。[查看三个场景的完整结果](04_simulations/results/example_150/README.md) · [查看汇总 CSV](04_simulations/results/example_150/summary.csv)

<details>
<summary><strong>用两条命令核对图中的数字</strong></summary>

```sh
Rscript --vanilla 04_simulations/check_results.R
Rscript --vanilla 05_references/check_claim.R
```

第一条应输出 `Verified 3150 records in 21 groups.`。第二条按重复编号配对，`MAR_Y` 行的覆盖率差为 16.00 个百分点，配对蒙特卡洛标准误为 3.15 个百分点。

</details>

## 复现实验

在 R 控制台安装一次 [mice](https://amices.org/mice/reference/mice.html)，再回到终端运行第 03 课。

```r
install.packages("mice")
```

```sh
Rscript --vanilla 03_inference/pooling.R
```

<details>
<summary><strong>从零生成 450 次模拟，核对全部 3,150 条记录</strong></summary>

```sh
Rscript --vanilla 04_simulations/tests/smoke_test.R
Rscript --vanilla sim_mi_vs_single.R --reps=150 --cores=2 --output=04_simulations/results/run_150
Rscript --vanilla 04_simulations/check_results.R 04_simulations/results/run_150
```

- 三个场景各重复 150 次。每次模拟生成 500 个样本，同一份数据交给七种方法分析。
- Windows 请用 `--cores=1`。输出目录已存在时，换一个新目录名，并同步修改最后一条命令。省略 `--reps` 时默认每场景重复 2,000 次。
- 使用 R 4.4.2、mice 3.19.0、种子 2026 和 2 核复跑时，三份 CSV 与仓库样例逐字节一致。版本、平台或核数变化可能改变随机结果。

[数据生成](04_simulations/code/data_generation.R) · [插补模型](04_simulations/code/imputation.R) · [统计推断](04_simulations/code/inference.R) · [汇总逻辑](04_simulations/code/simulation.R) · [实验配置](04_simulations/code/config.R)

</details>

[GitHub Actions](https://github.com/Furinaaa-Cancan/missing-data-imputation-research/actions/workflows/lessons.yml) 在推送到 `main` 或提交面向 `main` 的 PR 时逐课运行脚本，检查随附数据，并重新模拟和核对汇总。也可以手动运行[工作流](.github/workflows/lessons.yml)。

## 延伸阅读

[研究设计](00_research_questions/research_plan.md) · [Rubin 合并](03_inference/rubin_pooling.md) · [诊断与敏感性分析](03_inference/diagnostics.md) · [参考资料](05_references/README.md)

预测练习比较三个线性模型，未运行 TabPFN。上图衡量的是回归系数的区间覆盖率，不能据此判断哪种方法对新样本预测得更准。

---

作者自有的代码、教程文字和模拟结果采用 [MIT 许可证](LICENSE)。第三方论文、软件及其他引用材料遵循各自的许可条款。
