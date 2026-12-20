# 模拟结果

两个版本都写入独立子目录，三份 CSV 列名一致。Python 入口要求指定 `--output`，并在 `metadata.json` 记录种子、参数和软件版本。R 入口的默认目录名含运行时间；也可通过 `--output=04_simulations/results/新名称` 指定。程序拒绝覆盖已经存在的路径。

已保存的 [example_150 样例](example_150/README.md) 包含每场景 150 次重复的结果、解读与运行记录。

## 文件说明（随附 R 样例）

| 文件 | 内容 |
|---|---|
| `summary.csv` | 每个场景、每种方法的平均系数、偏差、标准误、覆盖率等 |
| `replications.csv` | 每次模拟、每种方法的系数、标准误、区间、缺失比例及适用的 FMI |
| `single_imputation_theory.csv` | proper 插补等理想化条件下的单次插补理论示意，不是各场景的预测或实测值 |
| `metadata.rds` | 可在 R 中读取的完整运行配置、起止时间、版本及源文件 MD5 |
| `metadata.txt` | 便于直接阅读的运行记录 |
| `session_info.txt` | R 和已加载软件包环境 |
| `imputation_events.csv` | 仅当 mice 记录事件时生成，保留场景、重复序号和模型信息；需检查事件原因 |

## 汇总指标

- `mean_est`：重复模拟的平均系数；真值由配置中的 `beta_x` 指定。
- `bias_pct`：相对偏差的百分数，`100 × (mean_est - beta_x) / beta_x`。
- `emp_se`：重复模拟中系数的经验标准差。
- `model_se`：各次分析报告的标准误的平均。
- `se_ratio`：`model_se / emp_se`；接近 1 不足以证明无偏或覆盖率正确。
- `coverage_pct`：95% 区间包含真值的模拟次数比例，单位为百分数。
- `coverage_mcse_pct`：覆盖率的蒙特卡洛标准误，单位为百分点，使用 `100 × sqrt(p(1-p)/R)`。极少重复下、特别是观测覆盖率为 0% 或 100% 时，这个代入估计不能表明真实误差为零。
- `mean_fmi`：目标系数 FMI 的平均，仅对 `mi` 和 `mi_aux` 有值；其余留空。
- `mean_missing_fraction`：每次模拟中 `X` 缺失比例的平均，范围 0–1。
- `n_rep`：每个场景的实际重复次数。

`replications.csv` 中 `lo、hi` 是每次报告的 95% 区间端点，`fmi` 仅属于对应 MI 模型。结果可用于重新计算汇总，不需要保存所有已补全数据集。

## 复现

在 R 中用 `readRDS("运行目录/metadata.rds")` 检查参数与版本。使用相同配置、软件版本、代码、操作系统与核数进行复现。当前沿用 L'Ecuyer-CMRG 与 `mclapply`；改变核数可能改变具体随机结果。源文件校验值用于检测代码是否改变，不能替代保存软件环境。

[返回项目入口](../../README.md) · [模拟实验说明](../README.md)
