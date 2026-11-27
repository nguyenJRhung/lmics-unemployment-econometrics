# Giai doan 3 - Cao Hoang Dung
# Tao Bang 4.4, Bang 4.7, Hinh 4.8 va ban ghi chu ket qua.
# Chay tu thu muc Phase 3: Rscript --vanilla Working/05_Dung_GhepBang_Robustness_TWFE.R

options(stringsAsFactors = FALSE)
options(width = 250)
suppressPackageStartupMessages({
  library(plm)
  library(lmtest)
  library(dplyr)
  library(ggplot2)
})

root <- normalizePath(getwd(), winslash = "/")
if (!file.exists(file.path(root, "Data/01_Data/data_model_df.RData")) &&
    file.exists(file.path(root, "../Data/01_Data/data_model_df.RData"))) {
  root <- normalizePath(file.path(root, ".."), winslash = "/")
}
input_dir <- file.path(root, "Working/Input")
out_dir <- file.path(root, "Working/Output")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "Tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "Figures"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "Handoff"), recursive = TRUE, showWarnings = FALSE)

load_env <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  e <- new.env(parent = globalenv())
  load(path, envir = e)
  e
}
data_env <- load_env(file.path(root, "Data/01_Data/data_model_df.RData"))
b_env <- load_env(file.path(root, "Data/03_Outputs/Handoff_RData/B_ban_giao_mo_hinh_baseline.RData"))
c_env <- load_env(file.path(root, "Data/03_Outputs/Handoff_RData/C_ban_giao_TWFE_subsample.RData"))
d_env <- load_env(file.path(input_dir, "D_ban_giao_robustness.rdata"))

dat <- as.data.frame(data_env$data_model_df)
fml <- c_env$formula_model
cluster_vcov <- c_env$tinh_cluster_se
models <- list(FEM = b_env$model_fem, TWFE = c_env$model_twfe)
cts <- list(
  FEM = coeftest(models$FEM, vcov. = b_env$cov_cluster_fem, df = df.residual(models$FEM)),
  TWFE = c_env$result_twfe
)
stopifnot(nrow(dat) == 916L, nobs(models$FEM) == 916L, nobs(models$TWFE) == 916L)

vars <- all.vars(fml)[-1]
labels <- c(
  lag_GDP_growth = "Tăng trưởng GDP (t-1)", lag_Inflation = "Lạm phát CPI (t-1)",
  lag_FDI = "FDI ròng (% GDP, t-1)", lag_Trade = "Độ mở thương mại (% GDP, t-1)",
  lag_Female_LFPR = "Tham gia LLLĐ nữ (t-1)",
  lag_Credit_private = "Tín dụng tư nhân (% GDP, t-1)",
  lag_log_GDP_pc = "Log GDP bình quân đầu người (t-1)"
)
stars <- function(p) ifelse(p < .01, "***", ifelse(p < .05, "**", ifelse(p < .10, "*", "")))
fmt <- function(x, digits = 4) ifelse(is.finite(x), formatC(x, digits = digits, format = "f"), "")

# Bang 4.4: he so goc giong nhau theo within estimator; SE robust theo cum quoc gia.
table44 <- data.frame(Variable = unname(labels[vars]), check.names = FALSE)
for (m in names(cts)) {
  ct <- cts[[m]]
  table44[[paste0(m, " estimate")]] <- vapply(vars, function(v) fmt(ct[v, "Estimate"]), character(1))
  table44[[paste0(m, " cluster SE")]] <- vapply(vars, function(v) paste0("(", fmt(ct[v, "Std. Error"]), ")"), character(1))
  table44[[paste0(m, " p-value")]] <- vapply(vars, function(v) fmt(ct[v, "Pr(>|t|)"]), character(1))
  table44[[paste0(m, " sig.")]] <- vapply(vars, function(v) stars(ct[v, "Pr(>|t|)"]), character(1))
}
meta44 <- data.frame(
  Statistic = c("Observations", "Country clusters", "Within R-squared", "Country effects", "Year effects"),
  FEM = c(nobs(models$FEM), length(unique(plm::index(models$FEM)[[1]])),
          fmt(summary(models$FEM)$r.squared["rsq"]), "Yes", "No"),
  TWFE = c(nobs(models$TWFE), length(unique(plm::index(models$TWFE)[[1]])),
           fmt(summary(models$TWFE)$r.squared["rsq"]), "Yes", "Yes")
)
write.csv(table44, file.path(out_dir, "Tables/Bang_4.4_Doi_chieu_FEM_vs_TWFE.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(meta44, file.path(out_dir, "Tables/Bang_4.4_Thong_tin_mo_hinh.csv"), row.names = FALSE, fileEncoding = "UTF-8")
capture.output({cat("BẢNG 4.4. Đối chiếu FEM một chiều và TWFE hai chiều\nSai số chuẩn vững Arellano HC1 theo cụm quốc gia trong ngoặc đơn.\n\n"); print(table44, row.names = FALSE); cat("\n"); print(meta44, row.names = FALSE)},
               file = file.path(out_dir, "Tables/Bang_4.4_Doi_chieu_FEM_vs_TWFE.txt"))

# Bang 4.7: Low subsample sensitivity using small-cluster t reference (G - 1 df).
low <- dat %>% filter(income == "Low income")
if (!"iso3c" %in% names(low)) stop("iso3c is required for cluster-robust inference")
q99 <- as.numeric(d_env$q01_99[2])
if (!is.finite(q99)) q99 <- as.numeric(quantile(dat$lag_Inflation, .99, na.rm = TRUE))
low_w <- dat %>% mutate(lag_Inflation = pmin(lag_Inflation, q99)) %>% filter(income == "Low income")
low_cap <- dat %>% filter(income == "Low income", lag_Inflation <= 100)
low_no_sdn <- low %>% filter(iso3c != "SDN")
low_calendar <- low %>% filter(!(iso3c == "GMB" & year == 2017))
datasets <- list(
  Low_baseline_G13 = low,
  Low_calendar_valid_excl_GMB2017 = low_calendar,
  Low_winsor_fullsample_q99 = low_w,
  Low_inflation_le_100 = low_cap,
  Low_excluding_Sudan = low_no_sdn
)
fit_panel <- function(df) {
  df <- df[order(df$iso3c, df$year), , drop = FALSE]
  pd <- pdata.frame(df, index = c("iso3c", "year"), drop.index = FALSE)
  model <- plm(fml, data = pd, model = "within", effect = "twoways")
  vc <- cluster_vcov(model)
  ct <- coeftest(model, vcov. = vc, df = max(1, length(unique(df$iso3c)) - 1))
  list(model = model, vc = vc, ct = ct, G = length(unique(df$iso3c)), N = nobs(model))
}
lowfits <- lapply(datasets, fit_panel)
sens_rows <- do.call(rbind, lapply(names(lowfits), function(nm) {
  z <- lowfits[[nm]]
  data.frame(Specification = nm, Variable = vars, Label = unname(labels[vars]),
    Estimate = vapply(vars, function(v) z$ct[v, "Estimate"], numeric(1)),
    Cluster_SE = vapply(vars, function(v) z$ct[v, "Std. Error"], numeric(1)),
    p_value = vapply(vars, function(v) z$ct[v, "Pr(>|t|)"], numeric(1)),
    N = z$N, Clusters = z$G, df = max(1, z$G - 1), stringsAsFactors = FALSE)
}))

# Pooled TWFE with Low x regressors; interaction estimates test coefficient differences.
dat$low_group <- as.integer(dat$income == "Low income")
int_fml <- as.formula(paste("Unemployment ~ low_group +", paste(vars, collapse = " + "), "+",
                           paste(paste0("low_group:", vars), collapse = " + ")))
pd_all <- pdata.frame(dat[order(dat$iso3c, dat$year), ], index = c("iso3c", "year"), drop.index = FALSE)
int_model <- plm(int_fml, data = pd_all, model = "within", effect = "twoways")
int_vc <- cluster_vcov(int_model)
int_cluster_count <- length(unique(dat$iso3c))
int_ct <- coeftest(int_model, vcov. = int_vc, df = int_cluster_count - 1)
int_rows <- data.frame(Variable = vars, Label = unname(labels[vars]),
  Difference_Low_minus_Middle = vapply(vars, function(v) int_ct[paste0("low_group:", v), "Estimate"], numeric(1)),
  Cluster_SE = vapply(vars, function(v) int_ct[paste0("low_group:", v), "Std. Error"], numeric(1)),
  p_value = vapply(vars, function(v) int_ct[paste0("low_group:", v), "Pr(>|t|)"], numeric(1)),
  N = nobs(int_model), Clusters = int_cluster_count, df = int_cluster_count - 1)
sens_out <- data.frame(Panel = "Low-income sensitivity", Specification = sens_rows$Specification,
  Variable = sens_rows$Variable, Label = sens_rows$Label, Estimate = sens_rows$Estimate,
  Cluster_SE = sens_rows$Cluster_SE, p_value = sens_rows$p_value, N = sens_rows$N,
  Clusters = sens_rows$Clusters, df = sens_rows$df)
interaction_out <- data.frame(Panel = "Low minus Middle interaction", Specification = "Pooled TWFE interaction",
  Variable = int_rows$Variable, Label = int_rows$Label, Estimate = int_rows$Difference_Low_minus_Middle,
  Cluster_SE = int_rows$Cluster_SE, p_value = int_rows$p_value, N = int_rows$N,
  Clusters = int_rows$Clusters, df = int_rows$df)
table47 <- rbind(sens_out, interaction_out)
write.csv(table47, file.path(out_dir, "Tables/Bang_4.7_Do_nhay_Low_va_Tuong_tac.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(int_rows, file.path(out_dir, "Tables/Bang_4.7_Kiem_dinh_tuong_tac.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Hinh 4.8: normalized time effects relative to 2015 (zero).
eff <- fixef(models$TWFE, effect = "time", type = "dfirst")
eff_df <- data.frame(year = as.integer(names(eff)), estimate = as.numeric(eff))
if (!2015L %in% eff_df$year) eff_df <- rbind(data.frame(year = 2015L, estimate = 0), eff_df)
eff_df <- eff_df[order(eff_df$year), ]
write.csv(eff_df, file.path(out_dir, "Figures/Hinh_4.8_Hieu_ung_nam_TWFE_data.csv"), row.names = FALSE, fileEncoding = "UTF-8")
p <- ggplot(eff_df, aes(x = year, y = estimate)) +
  geom_hline(yintercept = 0, color = "grey55", linewidth = .45) +
  geom_line(color = "#245B78", linewidth = .9) + geom_point(color = "#245B78", size = 2.4) +
  scale_x_continuous(breaks = eff_df$year) +
  labs(title = "Hiệu ứng năm trong mô hình TWFE", x = "Năm", y = "Hiệu ứng năm (2015 = 0)",
       caption = "Nguồn: Ước lượng TWFE từ data_model_df; hiệu ứng năm chuẩn hóa theo năm 2015.") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1), panel.grid.minor = element_blank())
ggsave(file.path(out_dir, "Figures/Hinh_4.8_Hieu_ung_nam_TWFE.png"), p, width = 9, height = 5.5, dpi = 300)

# Narrative-ready key checks and a compact human-readable table.
write.csv(sens_rows, file.path(out_dir, "Tables/Bang_4.7_Do_nhay_Low_chi_tiet.csv"), row.names = FALSE, fileEncoding = "UTF-8")
capture.output({
  cat("BẢNG 4.7. Độ nhạy nhóm thu nhập thấp và kiểm định tương tác Low–Middle\n")
  cat("Các p-value mô hình Low dùng t(G-1); kiểm định tương tác dùng t(88) với 89 cụm quốc gia.\n\n")
  cat("Phần A. Kiểm tra độ nhạy nhóm Low\n")
  print(sens_rows, row.names = FALSE)
  cat("\nPhần B. Kiểm định tương tác Low trừ Middle\n")
  print(int_rows, row.names = FALSE)
}, file = file.path(out_dir, "Tables/Bang_4.7_Do_nhay_Low_va_Tuong_tac.txt"))
save(int_model, int_vc, int_ct, lowfits, table44, table47, eff_df,
     file = file.path(out_dir, "Handoff/Dung_GD3_outputs.RData"))

cat("Created outputs under: ", out_dir, "\n", sep = "")
cat("Bảng 4.4 rows: ", nrow(table44), "; Bảng 4.7 rows: ", nrow(table47),
    "; Figure years: ", min(eff_df$year), "–", max(eff_df$year), "\n", sep = "")
