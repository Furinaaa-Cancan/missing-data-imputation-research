# 缺失数据分析 · 用 R 学预测、插补与统计推断

同一批数据，同一个回归模型，估计出来的系数都接近真值 **0.5**。为什么一种方法的 95% 置信区间覆盖了 143 次真值，另一种只覆盖了 119 次？

| 在同一场景中重复 150 次 | 平均系数 | 平均报告标准误 | 估计量的经验标准差 | 95% 区间覆盖率 |
| --- | ---: | ---: | ---: | ---: |
| 单次插补 `single` | 0.5047 | 0.0520 | 0.0791 | 79.3% |
| 多重插补并按 Rubin 规则合并 `mi` | 0.5065 | 0.0662 | 0.0657 | 95.3% |

这里让特征 `x` 是否缺失取决于已观测的结局 `y`，记为 `MAR_Y`。单次插补给出的标准误小于重复实验中估计量的实际波动，区间往往过窄。你可以从[逐次记录](04_simulations/results/example_150/replications.csv)自己算出这张表。

## 先跑一个例子

下载或克隆仓库，在根目录打开终端。装好 R 即可运行下面两条命令，无需联网、下载数据或重新做插补。

```sh
Rscript 04_simulations/check_results.R
Rscript 05_references/check_claim.R
```

第一条命令会显示 `Verified 3150 records in 21 groups.`。第二条会显示 `MAR_Y` 的配对覆盖率差为 **16.00 个百分点**。先想一想，为什么要按同一次模拟配对？第 05 课给出答案。

## 六节课，六个可运行的例子

每节课都可以单独运行。从 00 开始学习，或直接选感兴趣的问题。预测课看新样本的误差，推断课看系数与区间。

| 课程 | 动手解决的问题 | R 代码 |
| --- | --- | --- |
| [00 · 明确目标](00_research_questions/README.md) | 同一个回归模型，预测与推断分别看什么？ | [targets.R](00_research_questions/targets.R) |
| [01 · 缺失机制](01_foundations/README.md) | 缺失率相近，被遮住的样本也相近吗？ | [mechanisms.R](01_foundations/mechanisms.R) |
| [02 · 样本外预测](02_prediction/README.md) | 怎样用训练集的中位数处理新样本？ | [holdout.R](02_prediction/holdout.R) |
| [03 · 多重插补](03_inference/README.md) | 20 套插补数据中的不确定性如何合并？ | [pooling.R](03_inference/pooling.R) |
| [04 · 重复模拟](04_simulations/README.md) | 怎样从每次估计重建偏倚、标准误和覆盖率？ | [check_results.R](04_simulations/check_results.R) |
| [05 · 核对证据](05_references/README.md) | 怎样把一条结论追溯到原始记录，并量化模拟误差？ | [check_claim.R](05_references/check_claim.R) |

## 自己生成数据

全部数据由[生成模型](04_simulations/code/data_generation.R)模拟。第 03 课和重新运行模拟需要安装 [mice](https://amices.org/mice/reference/mice.html)。在 R 控制台执行一次 `install.packages("mice")`，然后在终端执行下面的命令。

```sh
Rscript 04_simulations/tests/smoke_test.R
Rscript sim_mi_vs_single.R --reps=150 --cores=2 --output=04_simulations/results/run_150
Rscript 04_simulations/check_results.R 04_simulations/results/run_150
```

Windows 请用 `--cores=1`。已有输出目录会被保护，再次运行时请换新目录名。直接运行入口且省略 `--reps` 时，默认每场景 2,000 次重复。

在 R 4.4.2、mice 3.19.0、种子 2026、2 核下，本次重跑的三份 CSV 与[随仓库提供的样例](04_simulations/results/example_150/README.md)逐字节一致。软件版本、平台或并行核数变化可能影响具体数值。

## 结果能说明什么

- [预测练习](02_prediction/holdout.R)使用一次训练集和测试集划分，比较三个线性模型。TabPFN 只在背景阅读中讨论，这里没有运行 TabPFN。
- [推断实验](04_simulations/code/simulation.R)比较三个缺失场景下的七种方法。450 次模拟产生 3,150 条方法记录，同一次模拟中的七个结果共享数据。
- [研究设计](00_research_questions/research_plan.md)与[诊断及敏感性分析](03_inference/diagnostics.md)保留了尚未运行的研究设想。阅读时请区分示例结果和待验证的问题。

## 许可

本仓库作者自有的代码、教程文字及模拟结果采用 [MIT 许可证](LICENSE)。引用的论文、软件、外部网页及其他第三方材料由各自权利人保留权利，遵循各自的许可条款。引用和链接不授予这些材料的再许可。
