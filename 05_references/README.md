# 05 · 文献资料与证据边界

[课程首页](../README.md) · [上一课](../04_simulations/README.md) · [R 代码](check_claim.R) · [Python 代码](../python/05_check_claim.py)

## 动手做 · 复核一句结论

在仓库根目录任选一条命令。首次使用 Python 时，先按[首页说明](../README.md)安装依赖。

```sh
Rscript --vanilla 05_references/check_claim.R
python python/05_check_claim.py
```

两份脚本都读取同一份已发布的 CSV。R 用 `merge` 配对，Python 用 `pivot` 把同一次重复的不同方法排在同一行。

待核对的句子是“在这份 `MAR_Y` 样例中，多重插补的区间覆盖率比单次插补高 16 个百分点”。先按 `scenario` 和 `replicate` 配对，再把每次的两个命中指示值相减。这样保留了两种方法在同一份数据上的相关性。

| 场景 | 多重插补命中 | 单次插补命中 | 覆盖率差（百分点） | 配对 MCSE（百分点） |
| --- | ---: | ---: | ---: | ---: |
| MAR_Y | 143/150 | 119/150 | 16.00 | 3.15 |
| MAR_A | 130/150 | 108/150 | 14.67 | 3.19 |
| MNAR_X | 140/150 | 115/150 | 16.67 | 3.20 |

MCSE 来自配对差值的样本标准差除以重复次数的平方根，再换算为百分点。它描述有限次模拟造成的随机波动。这些数值只对应[本仓库的生成过程](../04_simulations/code/data_generation.R)，不能代替文献中的其他实验。

**练习**　在 R 中把 `hit("single")` 改为 `hit("cca")`，或在 Python 中把 `group["single"]` 和 `group.single` 改为对应的 `cca` 列，同步更新输出标签。检查方向是否在三个场景都一致，并找出下面哪篇论文讨论完整病例分析。

---

调研日期：2026-10-07。本页列出实际使用的一手资料及其支持的范围。动态软件文档按访问时的说明解释；本轮未安装、运行或评测 TabPFN。

## 官方软件资料

| 来源 | 实际核对内容 | 可支持的结论 |
|---|---|---|
| [TabPFN 官方仓库 README](https://github.com/PriorLabs/TabPFN) | FAQ 明确回答支持 missing values | 官方支持原生缺失预测；不要求用户先独立补全全部特征 |
| [Prior Labs 的 TabPFN 产品说明](https://docs.priorlabs.ai/improving-performance) | 自动管理缺失及混合特征的使用说明 | 低预处理预测是其产品能力；不是任意缺失条件下的准确性定理 |
| [scikit-learn 插补与 NaN 支持列表](https://scikit-learn.org/stable/modules/impute.html) | 插补器、缺失标记、支持 NaN 的估计器 | 显式插补与原生缺失模型是不同候选途径 |
| [scikit-learn 数据泄漏说明](https://scikit-learn.org/stable/common_pitfalls.html#data-leakage) | 训练数据拟合预处理、验证应用规则、Pipeline | 常规归纳式验证不能先用全部数据学习插补参数 |
| [lavaan 估计与缺失值说明](https://lavaan.ugent.be/tutorial/est.html#missing-values) | MCAR/MAR 下的 full-information ML 与标准误 | 统计推断也存在不先显式补齐表格的分析途径 |

软件支持“缺失特征”不能泛化为支持缺失标签、任意特殊占位符或任意结构性不适用值。内部编码与架构可能随版本改变，本轮没有声称 TabPFN 各版本都以同一种方式处理缺失。

## 原始研究与理论资料

### Josse 等，2024

[On the consistency of supervised learning with missing values](https://link.springer.com/article/10.1007/s00362-024-01550-4)，Statistical Papers 65:5447–5479，DOI 10.1007/s00362-024-01550-4。

核对正文中预测与推断的区别、训练/测试缺失、样本外插补及结局不可用的讨论。它支持预测流程必须能够处理没有真实结局的新个体，也支持训练标签参与适当联合模型与预测时标签不可用之间的区分。不能把其理论条件省略后声称任何简单插补都最优。

### Le Morvan 等，2021

[What’s a good imputation to predict with missing values?](https://proceedings.neurips.cc/paper/2021/file/5fe8fdc79ce292c39c5f209d734b7206-Paper.pdf)，NeurIPS 34。

核对摘要与定理 3.1。论文研究的是强预测器及渐近条件下的预测风险，并指出精确恢复缺失特征不总是预测最优的前提。这不保证有限样本下任意预测器、任意填补规则或任意部署变化的性能。

### White 与 Carlin，2010

[Bias and efficiency of multiple imputation compared with complete-case analysis for missing covariate values](https://pubmed.ncbi.nlm.nih.gov/20842622/)，Statistics in Medicine 29:2920–2931，DOI 10.1002/sim.3944。

本轮核对论文摘要，包括缺失在给定协变量后与结局独立时的完整病例表现，以及 MI 并非在所有情形优于完整病例的结论。完整病例的条件回归适用范围还对照了下方教材章节；没有将摘要里的特定模拟结果当作任意模型的定理。

### Madley-Dowd 等，2019

[The proportion of missing data should not be used to guide decisions on multiple imputation](https://pubmed.ncbi.nlm.nih.gov/30878639/)，Journal of Clinical Epidemiology 110:63–73。

核对原始论文的摘要、研究设定与结论段。其模拟比较缺失比例、缺失信息及辅助变量，不支持仅依缺失比例决策；相关有利结果依赖 MAR 等设定。FMI 可帮助判断信息损失及效率，但本报告没有提出一个新的 FMI 阈值。

### Rockenschaub 等，2024

[Robust prediction under missingness shifts](https://arxiv.org/abs/2406.16484)，arXiv:2406.16484。

本轮核对摘要。论文区分可忽略与非可忽略的缺失机制变化及其对理想预测器的影响。本报告据此提示部署验证的必要性，没有断言每一种变化都会改变最佳预测函数。

### van Buuren，2018

[Flexible Imputation of Missing Data：When not to use multiple imputation](https://stefvanbuuren.name/fimd/sec-when.html)。

核对完整病例条件回归、仅结局缺失与辅助变量等适用范围。这里需要结合具体条件阅读，不能将“只有结局缺失”单独当作完整病例永远有效的充分条件。

## 本轮结论与尚未回答的问题

**已有证据支持：** 原生缺失预测不要求先独立插补；预测目标与参数推断不同；完整病例在某些目标和机制下有效；直接观测数据分析与 MI 都是候选路径；缺失比例不能单独作决策。

**基于这些证据的实践推导：** 先按目标与部署信息选择可行候选，再用相应的预测或推断标准比较；不要将当前统计模拟的区间问题推广为所有预测模型必须 MI。

**需要具体数据才能回答：** TabPFN 原生预测与某种外部插补组合谁更好、哪个缺失机制合理、是否能安全删除某变量、MI 能提升多少精度。第 02 课的线性回归演示没有比较 TabPFN。

[返回前置调研](../00_research_questions/README.md) · [预测分支](../02_prediction/README.md) · [统计分支](../03_inference/README.md)
