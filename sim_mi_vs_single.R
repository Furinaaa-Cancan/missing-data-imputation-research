#!/usr/bin/env Rscript
# 唯一运行入口：从任何工作目录执行均按此文件定位模块。
file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
if (length(file_arg) != 1L) stop("请用 Rscript 运行此入口。")
# Rscript 在 --file 参数中将路径空格编码成 ~+~。
script_path <- gsub("~+~", " ", sub("^--file=", "", file_arg), fixed = TRUE)
project_dir <- dirname(normalizePath(script_path, mustWork = TRUE))
module_paths <- c("04_simulations/code/config.R", "04_simulations/code/data_generation.R",
                  "04_simulations/code/imputation.R", "04_simulations/code/inference.R", "04_simulations/code/simulation.R")
for (path in module_paths) source(file.path(project_dir, path), encoding = "UTF-8")

args <- commandArgs(trailingOnly = TRUE)
if (identical(args, "--help")) {
  cat("用法：Rscript sim_mi_vs_single.R [--reps=次数] [--cores=核数] [--output=新目录]\n",
      "默认：每场景 2000 次重复，500 个样本，20 套插补，2 核；其余参数见 04_simulations/code/config.R。\n",
      "示例：Rscript sim_mi_vs_single.R --reps=150 --cores=2 --output=04_simulations/results/my_run_150\n",
      "相对输出路径以项目根目录为基准；已有输出目录不会被覆盖。\n", sep = "")
  quit(status = 0)
}
config <- default_config()
output_dir <- file.path(project_dir, "04_simulations", "results", paste0("run_", format(Sys.time(), "%Y%m%d_%H%M%S", tz = "Asia/Shanghai")))
seen <- character()
for (arg in args) {
  if (!grepl("^--(reps|cores|output)=.+$", arg)) stop("未知参数：", arg, "；请查看 --help。")
  pos <- regexpr("=", arg, fixed = TRUE)
  key <- substr(arg, 3L, pos - 1L)
  value <- substring(arg, pos + 1L)
  if (key %in% seen) stop("重复参数：", key)
  seen <- c(seen, key)
  if (key == "output") {
    output_dir <- path.expand(value)
    if (!grepl("^(/|[A-Za-z]:)", output_dir)) output_dir <- file.path(project_dir, output_dir)
  } else {
    if (!grepl("^[0-9]+$", value)) stop(key, " 必须是整数。")
    config[[if (key == "reps") "n_rep" else "n_cores"]] <- as.numeric(value)
  }
}
validate_config(config)
if (file.exists(output_dir)) stop("输出路径已存在，请选择新目录：", output_dir)
if (!requireNamespace("mice", quietly = TRUE)) stop("缺少 R 包 mice；请先安装 mice。")
started_at <- Sys.time()
result <- run_simulations(config)
write_results(result, config, output_dir, project_dir, started_at)
cat("结果已保存：", normalizePath(output_dir), "\n", sep = "")
