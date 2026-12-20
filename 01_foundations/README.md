# 01 · 共同基础

[课程首页](../README.md) · [上一课](../00_research_questions/README.md) · [下一课](../02_prediction/README.md) · [查看完整代码](mechanisms.R)

## 动手做 · 看见被遮住的样本

在仓库根目录运行

```sh
Rscript 01_foundations/mechanisms.R
```

固定完整数据和随机数，只改变[缺失概率公式](../04_simulations/code/data_generation.R)。`MAR_Y` 用已观测的 `y`，`MAR_A` 用辅助变量 `a`，`MNAR_X` 用将被遮住的 `x` 自身。

三行的缺失率分别为 **40.2%、41.2%、39.6%**。对比 `observed_x` 和 `hidden_x`，你会看到即便缺失比例接近，被遮住的值也可能很不同。真实调查中通常看不到 `hidden_x`，这里靠模拟保留的完整表才能核对。

**练习**　把三个场景的随机种子一起改成 43。重新比较均值差，并解释为什么不能只看缺失率判断 MAR 或 MNAR。

---

先明确研究目标和可用信息，再解释缺失机制及插补方法的作用。

| 文档 | 核心内容 |
|---|---|
| [插补本质](imputation.md) | 个体缺失值预测、目标参数估计与不确定性的区别；正文主要从统计推断角度展开 |
| [缺失机制](missingness.md) | MCAR、MAR、MNAR、信息集，以及完整病例回归的特定有效情形 |

理解上述概念后，可分别进入 [机器学习预测](../02_prediction/README.md) 和 [统计学推断](../03_inference/README.md)。MICE 与 Rubin 的详细内容位于推断分支，具体实现集中在 [模拟实验](../04_simulations/README.md)。

原始论文与官方资料统一记录在 [文献资料](../05_references/README.md)，便于区分已核对事实、实践推导和尚需数据回答的问题。

[返回研究主线](../00_research_questions/research_plan.md) · [返回总目录](../README.md)
