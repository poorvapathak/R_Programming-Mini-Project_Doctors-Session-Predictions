# ────────────────────────────────────────────────────────────────
# EDA Script for R (Safe for Rscript execution in VS Code)
# Author: Poorva Pathak
# ────────────────────────────────────────────────────────────────

# 1. Set CRAN Mirror & Install Packages if Needed
options(repos = c(CRAN = "https://cloud.r-project.org"))

required_packages <- c("readr", "ggplot2", "dplyr", "lubridate", 
                       "reshape2", "readxl", "corrplot")

installed_packages <- rownames(installed.packages())
for (pkg in required_packages) {
  if (!(pkg %in% installed_packages)) {
    install.packages(pkg)
  }
}

# 2. Load Libraries
library(readr)
library(readxl)
library(dplyr)
library(lubridate)
library(ggplot2)
library(reshape2)
library(corrplot)

# 3. Load Dataset
# Replace with actual path or use file.choose() for manual selection
file_path <- "dummy_npi_data.xlsx - Dataset.csv"
df <- read_csv(file_path)

# 4. Dataset Info
cat("Dataset Info:\n")
print(str(df))

cat("\nFirst 5 Rows:\n")
print(head(df, 5))

# 5. Datetime Conversion
df$`Login Time` <- as.POSIXct(df$`Login Time`, format="%Y-%m-%d %H:%M:%S", tz="UTC")
df$`Logout Time` <- as.POSIXct(df$`Logout Time`, format="%Y-%m-%d %H:%M:%S", tz="UTC")

# 6. Extract Hours
df$Login_Hour <- hour(df$`Login Time`)
df$Logout_Hour <- hour(df$`Logout Time`)

# 7. Frequency Tables
cat("\nMost common login hours:\n")
print(table(df$Login_Hour))

cat("\nMost common logout hours:\n")
print(table(df$Logout_Hour))

# 8. Correlation Heatmap
# Select only numeric columns that exist
cor_columns <- c("Usage Time (mins)", "Count of Survey Attempts", 
                 "Login_Hour", "Logout_Hour", "Survey_Rate")
existing_cor_columns <- intersect(cor_columns, names(df))

numeric_cols <- df %>% 
  select(all_of(existing_cor_columns))

# Check if we have at least two columns to correlate
if (ncol(numeric_cols) >= 2) {
  cor_matrix <- cor(numeric_cols, use = "complete.obs")
  
  # Save and show correlation heatmap
  png("correlation_heatmap.png", width=800, height=700)
  corrplot(cor_matrix, method = "color", type = "upper", tl.col = "black",
           addCoef.col = "black", number.cex = 0.7,
           title = "Feature Correlation", mar=c(0,0,1,0))
  dev.off()
  
  cat("\n✅ Correlation heatmap saved as 'correlation_heatmap.png'\n")
} else {
  cat("\n⚠️ Not enough numeric columns for correlation heatmap.\n")
}
