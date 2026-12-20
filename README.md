# 缺失数据分析 · R 与 Python

六节中文实操课，用同一套模拟问题学习预测、插补与统计推断。每节都有两份可独立运行的代码，任选一种语言即可。

[从第 00 课开始](00_research_questions/README.md)　·　[查看实验记录](04_simulations/results/example_150/README.md)　·　[查看 CI 状态](https://github.com/Furinaaa-Cancan/missing-data-imputation-research/actions/workflows/lessons.yml)

## 课程地图

| 课程 | 本节要回答的问题 | R | Python |
| :--- | :--- | :---: | :---: |
| [00　研究目标](00_research_questions/README.md) | 估计系数和预测新样本，分别看什么指标？ | [代码](00_research_questions/targets.R) | [代码](python/00_targets.py) |
| [01　缺失机制](01_foundations/README.md) | 缺失率相近，被遮住的样本也相似吗？ | [代码](01_foundations/mechanisms.R) | [代码](python/01_mechanisms.py) |
| [02　样本外预测](02_prediction/README.md) | 为什么不能用测试集计算插补中位数？ | [代码](02_prediction/holdout.R) | [代码](python/02_holdout.py) |
| [03　多重插补](03_inference/README.md) | 怎样合并 20 套插补数据中的不确定性？ | [代码](03_inference/pooling.R) | [代码](python/03_pooling.py) |
| [04　重复模拟](04_simulations/README.md) | 怎样从逐次记录重算偏倚和覆盖率？ | [代码](04_simulations/check_results.R) | [代码](python/04_check_results.py) |
| [05　证据核对](05_references/README.md) | 怎样配对比较两种方法的区间覆盖率？ | [代码](05_references/check_claim.R) | [代码](python/05_check_claim.py) |

**学预测**　00 → 01 → 02　　**学统计推断**　00 → 01 → 03 → 04 → 05

## 跑通第一课

在仓库根目录打开终端。脚本会生成数据、拟合线性模型，并输出系数的 95% 置信区间和测试集预测误差 RMSE。

### R

```sh
Rscript --vanilla 00_research_questions/targets.R
```

第 03 课和重新运行模拟需要 [mice](https://amices.org/mice/reference/mice.html)，可在 R 控制台执行 `install.packages("mice")`。其他五课只用 R 自带的包。

### Python

建议使用 Python 3.12 和独立虚拟环境。首次运行前安装 NumPy、SciPy 和 pandas。

```sh
python -m pip install -r python/requirements.txt
python python/00_targets.py
```

两种语言使用独立的随机数流。第 00–03 课的具体数值会有差异，第 04–05 课默认读取同一份[模拟记录](04_simulations/results/example_150/replications.csv)，可以直接对照。

## 一个值得复核的结果

当 `x` 的缺失概率取决于已观测的 `y` 时，两种方法估计的平均系数都接近真值 **0.5**。它们给出的 95% 置信区间同样可靠吗？

| 方法 | 平均系数 | 平均标准误 | 区间包含真值 | 覆盖率 |
| :--- | ---: | ---: | ---: | ---: |
| 单次插补 | 0.5047 | 0.0520 | 119 / 150 | 79.3% |
| 多重插补 | 0.5065 | 0.0662 | 143 / 150 | 95.3% |

在这组 `MAR_Y` 模拟中，单次插补报告的平均标准误为 0.0520，低于系数在重复抽样中的经验标准差 0.0791。估计值看起来接近，区间覆盖率却相差 **16 个百分点**。[第 05 课](05_references/README.md)带你从原始记录算出这个差值。

## 复现实验

三个场景各重复 150 次，每次生成 500 个样本，并在同一批样本上比较七种方法。下列命令会创建新目录。再次运行时请更换输出目录名，避免覆盖已有结果。

<details>
<summary><strong>R · 用 mice 生成数据并检查结果</strong></summary>

```sh
Rscript --vanilla 04_simulations/tests/smoke_test.R
Rscript --vanilla sim_mi_vs_single.R --reps=150 --cores=2 --output=04_simulations/results/run_150
Rscript --vanilla 04_simulations/check_results.R 04_simulations/results/run_150
```

Windows 请用 `--cores=1`。省略 `--reps` 时，R 入口默认每场景重复 2,000 次。使用 R 4.4.2、mice 3.19.0、种子 2026 和 2 核复跑时，三份 CSV 与仓库样例逐字节一致。软件版本、平台或核数变化可能影响具体数值。

[数据生成](04_simulations/code/data_generation.R) · [插补模型](04_simulations/code/imputation.R) · [统计推断](04_simulations/code/inference.R) · [结果汇总](04_simulations/code/simulation.R) · [参数配置](04_simulations/code/config.R)

</details>

<details>
<summary><strong>Python · 用正态回归插补生成数据并检查结果</strong></summary>

```sh
python python/test_models.py
python python/sim_mi_vs_single.py --reps 150 --output 04_simulations/results/python_150
python python/04_check_results.py 04_simulations/results/python_150
```

Python 版针对本教程只有 `x` 一列缺失的情形，抽取正态回归参数和残差，生成 20 套插补值。它覆盖默认的 `norm` 实验，未实现多列缺失时的链式迭代或可选的 `pmm` 方法。

[模型与合并公式](python/models.py) · [七种方法的实现](python/sim_mi_vs_single.py) · [数值核对](python/test_models.py)

</details>

两种语言都应输出 `Verified 3150 records in 21 groups.`。[自动检查](.github/workflows/lessons.yml)在推送到主分支、提交面向主分支的 PR 或手动触发时运行，逐课检查脚本，并用 R 独立复核 Python 生成的汇总结果。

## 延伸阅读

[研究设计](00_research_questions/research_plan.md) · [Rubin 合并](03_inference/rubin_pooling.md) · [诊断与敏感性分析](03_inference/diagnostics.md) · [参考资料](05_references/README.md)

预测练习比较三个线性模型，未运行 TabPFN。统计模拟中的区间覆盖率不能直接用来判断哪种方法对新样本预测得更准。

---

作者自有的代码、教程文字和模拟结果采用 [MIT 许可证](LICENSE)。第三方论文、软件及其他引用材料遵循各自的许可条款。
