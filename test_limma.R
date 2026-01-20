# ==============================================================================
# Script: test_limma.R
# Goal: Test the run_limma function with real TCGA data
# ==============================================================================

# 1. 设置工作目录 (确保 R 能找到你的文件)
# 如果你已经创建了 R Project，这一步可以跳过；否则请手动设置
# setwd("D:/你的/文件夹/路径")

# 2. 加载你的工具脚本
if (file.exists("run_limma.r")) {
  source("limma.r")
  message("✅ 成功加载 run_limma.r本地数据库")
else {
  stop("❌ 找不到 limma.r，请检查文件名是否写对！")
}

# 3. 读取清洗后的数据 (上一步生成的 CSV)
message("⏳ 正在读取数据...")
# check.names=FALSE 很重要，防止 R 把样本名里的 "-" 变成 "."
expr_data <- read.csv("TCGA-ACC_Symbol_Max.csv", row.names = 1, check.names = FALSE)
message(paste0("数据加载完成: ", nrow(expr_data), " 基因, ", ncol(expr_data), " 样本"))

# 4. 数据预处理 (面试关键点：Log 转换)
# limma 要求数据服从正态分布，而原始的 TPM/FPKM 是偏态的，必须 log 处理
# +1 是为了避免 log(0) 出现无穷大
message("🔧 执行 Log2 转化 (log2(TPM+1))...")
expr_data_log <- log2(expr_data + 1)

# 5. 自动生成分组信息 (TCGA 巴洛克法则)
# 样本名第 14-15 位数字：01-09 是肿瘤，10-29 是正常
message(" 正在根据 TCGA 样本名解析分组...")
sample_ids <- colnames(expr_data_log)

# 提取第 14, 15 位字符
sample_type_code <- substr(sample_ids, 14, 15)

# 创建分组向量
group_list <- ifelse(as.numeric(sample_type_code) < 10, "Tumor", "Normal")

# 检查一下正常样本够不够
table(group_list)
if(sum(group_list == "Normal") < 2) {
  warning("⚠️ 警告：正常样本太少 (<2)，无法进行有效的统计检验！(这是数据问题，不是代码问题)")
}

# 6. 启动差异分析！(调用你的函数)

# 假如你的数据里有 Normal，下面这行就能跑通
tryCatch({
  deg_res <- run_limma(expr_data_log, group_list, control_group = "Normal")
  
  # 7. 查看并保存结果
  print(head(deg_res))
  write.csv(deg_res, "Final_Diff_Genes.csv")
  message("💾 结果已保存为 Final_Diff_Genes.csv")
  
}, error = function(e) {
  message("运行出错" , e$message)
})
