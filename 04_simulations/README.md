# 04 · 模拟实验：让真值可见，再检查方法

[课程首页](../README.md) · [上一课](../03_inference/README.md) · [下一课](../05_references/README.md) · [R 代码](check_results.R) · [Python 代码](../python/04_check_results.py)

## 动手做 · 从置信区间重建覆盖率

在仓库根目录任选一条命令。首次使用 Python 时，先按[首页说明](../README.md)安装依赖。

```sh
Rscript --vanilla 04_simulations/check_results.R
python python/04_check_results.py
```

先不运行大规模模拟。脚本从[逐次记录](results/example_150/replications.csv)找出同一场景、同一方法的 150 行，判断 `lo <= 0.5 & hi >= 0.5`。这些逻辑值的平均数就是区间覆盖率。随后核对 21 组的系数、偏倚、标准误、覆盖率及模拟误差等字段。

在 `MAR_Y` 中，`single` 的 `se_ratio` 约为 **0.657**，`mi` 约为 **1.007**。这个比值的分子是平均报告标准误，分母是系数在重复抽样中的经验标准差。比值接近 1 仍需结合偏倚和覆盖率判断。

**练习**　把脚本末尾筛选的 `MAR_Y` 换成 `MAR_A`，比较 `mi` 和 `mi_aux`。哪一个模型使用了决定缺失概率的变量？

---

模拟的优势是知道生成真值。这里每次先生成完整数据，再按指定机制遮蔽 `X`，随后让不同方法分析同一份数据，检查对 `beta_x=0.5` 的推断。重复整个过程，才能区分一次抽样的偶然结果与方法的长期表现。

## 用 Python 生成一份新样例

[模拟入口](../python/sim_mi_vs_single.py)默认每场景 150 次重复。与 R 一样，七种方法在每次重复中共享样本。仅 `x` 有缺失，其余预测变量完整，因此 Python 直接生成 20 套正态回归插补。可选的 PMM 与多变量链式插补不在此示例中。

```sh
python python/sim_mi_vs_single.py --reps 150 --output 04_simulations/results/python_150
python python/04_check_results.py 04_simulations/results/python_150
```

也可把相同的输出目录交给 `Rscript --vanilla 04_simulations/check_results.R` 检查。核对的是逐次记录与汇总表的关系。不同随机数流产生的 CSV 无需逐行相同。

## R 参数与运行入口

[配置文件](code/config.R) 集中管理实验参数；默认每次 500 个样本、20 套插补、每个场景 2000 次重复，插补方法为 `norm`。[模拟运行模块](code/simulation.R) 组织各场景与结果汇总，根目录的[入口脚本](../sim_mi_vs_single.R) 保持原名称。

在项目根目录运行：

```sh
Rscript sim_mi_vs_single.R --help
Rscript sim_mi_vs_single.R --reps=20 --cores=1 --output=04_simulations/results/quick_check
Rscript sim_mi_vs_single.R
```

命令行只支持 `--reps=整数`、`--cores=整数`、`--output=目录` 和 `--help`；其他实验设置修改配置文件。小规模运行适合检查流程，不能代替正式模拟的统计精度。

## 七种方法与读数

| 方法 | 含义 |
|---|---|
| `full` | 遮蔽前完整数据的理想参照 |
| `cca` | 只分析完整病例 |
| `mi` | 用 `Y、Z` 插补，再合并 |
| `mi_aux` | 插补额外使用 `A`，再合并 |
| `single` | 第一套插补数据的普通回归 |
| `average` | 单元格填充值平均后的普通回归 |
| `stack` | 堆叠全部插补数据后的普通回归 |

先看平均估计与偏差，再比较重复间估计的经验标准差和方法报告的平均标准误，最后看 95% 区间覆盖率。标准误比接近 1 只能说明这一项较为匹配，不能单独排除偏差。缺失比例与 FMI 也应分别报告和解释。

覆盖率本身存在模拟误差：若真实覆盖率约为 `p`，有效重复数为 `R`，覆盖比例的蒙特卡洛标准误约为 `sqrt(p(1-p)/R)`。例如 2000 次重复、覆盖率约 95% 时，约为 0.49 个百分点。少量重复只能提供粗略线索，方法排名和微小差异都应谨慎解释。

每次运行在输出目录保存 `summary.csv`、`replications.csv`、`metadata.rds` 和 `session_info.txt`，分别用于汇总、逐次追溯、参数记录和环境复现。[冒烟测试](tests/smoke_test.R) 检查基本流程；结果解释还需结合模型假设。

已完成的 [150 次重复样例及解读](results/example_150/README.md) 包含三场景、七种方法的汇总表，以及 3,150 行可复核的逐次结果。它适合展示明显差异；正式研究可增加重复次数，并同时检查覆盖率的蒙特卡洛误差。

[返回项目入口](../README.md) · [上一模块：Rubin 合并](../03_inference/rubin_pooling.md) · [下一模块：诊断与敏感性](../03_inference/diagnostics.md)
