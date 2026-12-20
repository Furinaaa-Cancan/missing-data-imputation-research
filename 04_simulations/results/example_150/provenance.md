# 运行记录与目录整理说明

`example_150` 是已完成的统计推断样例：三个场景，每场景 150 次重复，每次 20 套插补。整理目录后，其汇总 CSV、逐次 CSV、理论示意 CSV、原始 metadata 和 session 信息保持原始内容。

## 源码快照

[source_snapshot.zip](source_snapshot.zip) 包含此次目录整理之前、与该次运行元数据校验值一致的六个源码文件。压缩包内保留当时的相对路径，便于对照 `metadata.rds` 中的 `source_md5`。

该快照用于追溯历史运行。当前实验入口使用 `04_simulations/code/` 中的代码。

| 运行当时的路径 | 当前实验文件 |
|---|---|
| `sim_mi_vs_single.R` | 项目根目录的同名入口；定位和默认输出路径已更新 |
| `02_缺失机制/data_generation.R` | `04_simulations/code/data_generation.R` |
| `03_MICE插补/imputation.R` | `04_simulations/code/imputation.R` |
| `04_Rubin合并/inference.R` | `04_simulations/code/inference.R` |
| `05_模拟实验/config.R` | `04_simulations/code/config.R` |
| `05_模拟实验/simulation.R` | `04_simulations/code/simulation.R`；新运行的源码记录路径已更新 |

## 如何解释旧元数据

旧元数据中的路径是运行当时的结构，并非当前文件位置。当前路径改动会改变入口与汇总模块的文件校验值，因此核对这次历史运行时应使用压缩包内的源码。新运行会记录当前源码及当前路径。

此次调整涉及目录导航、代码定位与默认输出目录，数据生成公式、插补方法、七种分析方法及参数定义继续由当前代码给出。

[返回样例解读](README.md) · [返回实验目录](../../README.md) · [返回总目录](../../../README.md)
