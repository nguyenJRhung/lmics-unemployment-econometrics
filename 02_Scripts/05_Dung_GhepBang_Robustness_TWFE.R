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
  library(sandwich)
})

find_project_root <- function(start = getwd()) {
  candidates <- unique(normalizePath(file.path(start, c(".", "..", "../..")),
                                     winslash = "/", mustWork = FALSE))
  for (candidate in candidates) {
    if (file.exists(file.path(candidate, "01_Data/data_model_df.RData"))) {
      return(list(root = candidate, data_prefix = ""))
    }
    if (file.exists(file.path(candidate, "Data/01_Data/data_model_df.RData"))) {
      return(list(root = candidate, data_prefix = "Data"))
    }
  }
  stop("Cannot find project root (01_Data/data_model_df.RData) from: ", start)
}
proj <- find_project_root()
base_dir <- if (nzchar(proj$data_prefix)) file.path(proj$root, proj$data_prefix) else proj$root
output_dir <- file.path(base_dir, "03_Outputs")
table_dir <- file.path(output_dir, "Tables")
figure_dir <- file.path(output_dir, "Figures")
handoff_dir <- file.path(output_dir, "Handoff_RData")
dir.create(table_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(handoff_dir, recursive = TRUE, showWarnings = FALSE)

load_env <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path)
  e <- new.env(parent = globalenv())
  load(path, envir = e)
  e
}
data_env <- load_env(file.path(base_dir, "01_Data/data_model_df.RData"))
b_env <- load_env(file.path(handoff_dir, "B_ban_giao_mo_hinh_baseline.RData"))
c_env <- load_env(file.path(handoff_dir, "C_ban_giao_TWFE_subsample.RData"))
d_env <- load_env(file.path(handoff_dir, "D_ban_giao_robustness.RData"))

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
write.csv(table44, file.path(table_dir, "Bang_4.4_Doi_chieu_FEM_vs_TWFE.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(meta44, file.path(table_dir, "Bang_4.4_Thong_tin_mo_hinh.csv"), row.names = FALSE, fileEncoding = "UTF-8")
capture.output({cat("BẢNG 4.4. Đối chiếu FEM một chiều và TWFE hai chiều\nSai số chuẩn vững Arellano HC1 theo cụm quốc gia trong ngoặc đơn.\n\n"); print(table44, row.names = FALSE); cat("\n"); print(meta44, row.names = FALSE)},
               file = file.path(table_dir, "Bang_4.4_Doi_chieu_FEM_vs_TWFE.txt"))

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
middle_fit <- fit_panel(dat %>% filter(income != "Low income"))
sens_rows <- do.call(rbind, lapply(names(lowfits), function(nm) {
  z <- lowfits[[nm]]
  data.frame(Specification = nm, Variable = vars, Label = unname(labels[vars]),
    Estimate = vapply(vars, function(v) z$ct[v, "Estimate"], numeric(1)),
    Cluster_SE = vapply(vars, function(v) z$ct[v, "Std. Error"], numeric(1)),
    p_value = vapply(vars, function(v) z$ct[v, "Pr(>|t|)"], numeric(1)),
    N = z$N, Clusters = z$G, df = max(1, z$G - 1), stringsAsFactors = FALSE)
}))

# Pooled TWFE interactions test Low-Middle slope differences. The primary
# specification allows year effects to differ by income group, matching the
# separate subgroup models in Table 4.5. Common year effects are retained as a comparison.
dat$low_group <- as.integer(dat$income == "Low income")
int_fml <- as.formula(paste("Unemployment ~ low_group +", paste(vars, collapse = " + "), "+",
                           paste(paste0("low_group:", vars), collapse = " + ")))
dat$year_factor <- factor(as.character(dat$year), levels = as.character(sort(unique(dat$year))))
pd_all <- pdata.frame(dat[order(dat$iso3c, dat$year), ], index = c("iso3c", "year"), drop.index = FALSE)
int_cluster_count <- length(unique(dat$iso3c))
int_common_model <- plm(int_fml, data = pd_all, model = "within", effect = "twoways")
int_separate_year_fml <- as.formula(paste(paste(deparse(int_fml), collapse = " "), "+ low_group:year_factor"))
int_separate_year_model <- plm(int_separate_year_fml, data = pd_all, model = "within", effect = "twoways")
interaction_rows <- function(model, specification) {
  vc <- cluster_vcov(model)
  ct <- coeftest(model, vcov. = vc, df = int_cluster_count - 1)
  interaction_term <- function(v) {
    candidates <- c(paste0(v, ":low_group"), paste0("low_group:", v))
    found <- candidates[candidates %in% rownames(ct)]
    if (!length(found)) stop("Missing interaction coefficient for ", v, " in ", specification)
    found[1]
  }
  data.frame(Specification = specification, Variable = vars, Label = unname(labels[vars]),
    Difference_Low_minus_Middle = vapply(vars, function(v) ct[interaction_term(v), "Estimate"], numeric(1)),
    Cluster_SE = vapply(vars, function(v) ct[interaction_term(v), "Std. Error"], numeric(1)),
    p_value = vapply(vars, function(v) ct[interaction_term(v), "Pr(>|t|)"], numeric(1)),
    N = nobs(model), Clusters = int_cluster_count, df = int_cluster_count - 1,
    stringsAsFactors = FALSE)
}
int_rows_separate_year <- interaction_rows(int_separate_year_model, "Separate year effects by income group (primary)")
int_rows_common_year <- interaction_rows(int_common_model, "Common year effects (comparison)")
int_rows <- rbind(int_rows_separate_year, int_rows_common_year)
# The separate-year interaction model must reproduce the standalone subgroup slopes.
int_sep_coefs <- coef(int_separate_year_model)
stopifnot(max(abs(int_sep_coefs[vars] - coef(middle_fit$model)[vars])) < 1e-8)
stopifnot(max(abs(int_sep_coefs[vars] + int_rows_separate_year$Difference_Low_minus_Middle -
                   coef(lowfits$Low_baseline_G13$model)[vars])) < 1e-8)
sens_out <- data.frame(Panel = "Low-income sensitivity", Specification = sens_rows$Specification,
  Variable = sens_rows$Variable, Label = sens_rows$Label, Estimate = sens_rows$Estimate,
  Cluster_SE = sens_rows$Cluster_SE, p_value = sens_rows$p_value, N = sens_rows$N,
  Clusters = sens_rows$Clusters, df = sens_rows$df)
interaction_out <- data.frame(Panel = "Low minus Middle interaction", Specification = int_rows$Specification,
  Variable = int_rows$Variable, Label = int_rows$Label, Estimate = int_rows$Difference_Low_minus_Middle,
  Cluster_SE = int_rows$Cluster_SE, p_value = int_rows$p_value, N = int_rows$N,
  Clusters = int_rows$Clusters, df = int_rows$df)
table47 <- rbind(sens_out, interaction_out)
write.csv(table47, file.path(table_dir, "Bang_4.7_Do_nhay_Low_va_Tuong_tac.csv"), row.names = FALSE, fileEncoding = "UTF-8")
write.csv(int_rows, file.path(table_dir, "Bang_4.7_Kiem_dinh_tuong_tac.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Hinh 4.8: year-dummy effects relative to 2015 (zero).
# The panel is unbalanced. Extracting separate year effects with fixef.plm()
# does not reproduce the LSDV year-dummy contrasts in this sample, so estimate
# the identical TWFE specification with country and year indicators directly.
dat$year_factor <- factor(as.character(dat$year), levels = as.character(sort(unique(dat$year))))
time_formula <- as.formula(paste("Unemployment ~", paste(vars, collapse = " + "),
                                 "+ factor(iso3c) + year_factor"))
time_lm <- lm(time_formula, data = dat)
time_vcov <- sandwich::vcovCL(time_lm, cluster = dat$iso3c, type = "HC1")
stopifnot(max(abs(coef(time_lm)[vars] - coef(models$TWFE))) < 1e-8)
time_years <- as.integer(levels(dat$year_factor))
time_terms <- paste0("year_factor", time_years[-1L])
time_coef <- coef(time_lm)
time_df <- length(unique(dat$iso3c)) - 1L
tcrit <- qt(.975, df = time_df)
eff_df <- data.frame(year = time_years, estimate = 0, cluster_se = NA_real_,
                     p_value = NA_real_, lower_95 = NA_real_, upper_95 = NA_real_)
for (j in seq_along(time_terms)) {
  term <- time_terms[j]
  est <- unname(time_coef[term])
  se <- sqrt(time_vcov[term, term])
  pval <- 2 * pt(-abs(est / se), df = time_df)
  eff_df[j + 1L, c("estimate", "cluster_se", "p_value", "lower_95", "upper_95")] <-
    c(est, se, pval, est - tcrit * se, est + tcrit * se)
}
write.csv(eff_df, file.path(figure_dir, "Hinh_4.8_Hieu_ung_nam_TWFE_data.csv"), row.names = FALSE, fileEncoding = "UTF-8")
p <- ggplot(eff_df, aes(x = year, y = estimate)) +
  geom_hline(yintercept = 0, color = "grey55", linewidth = .45) +
  geom_errorbar(data = subset(eff_df, year != 2015), aes(ymin = lower_95, ymax = upper_95),
                width = .16, color = "#6B8795", linewidth = .55) +
  geom_line(color = "#245B78", linewidth = .9) + geom_point(color = "#245B78", size = 2.4) +
  scale_x_continuous(breaks = eff_df$year) +
  labs(title = "Hiệu ứng năm trong mô hình TWFE", x = "Năm", y = "Chênh lệch thất nghiệp có điều kiện (điểm %, 2015 = 0)",
       caption = "Chấm: ước lượng năm so với 2015; vạch: khoảng tin cậy 95% với sai số chuẩn cụm quốc gia. Nguồn: data_model_df.") +
  theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1), panel.grid.minor = element_blank())
ggsave(file.path(figure_dir, "Hinh_4.8_Hieu_ung_nam_TWFE.png"), p, width = 9, height = 5.5, dpi = 300)

# Narrative-ready key checks and a compact human-readable table.
write.csv(sens_rows, file.path(table_dir, "Bang_4.7_Do_nhay_Low_chi_tiet.csv"), row.names = FALSE, fileEncoding = "UTF-8")
format_inference_table <- function(x) {
  x$Estimate <- paste0(fmt(x$Estimate), stars(x$p_value))
  x$Cluster_SE <- paste0("(", fmt(x$Cluster_SE), ")")
  x$p_value <- ifelse(x$p_value < .0001, "<0.0001", fmt(x$p_value))
  x
}
sens_print <- format_inference_table(sens_rows)
interaction_print <- format_inference_table(data.frame(
  Specification = int_rows$Specification, Variable = int_rows$Variable, Label = int_rows$Label,
  Estimate = int_rows$Difference_Low_minus_Middle, Cluster_SE = int_rows$Cluster_SE,
  p_value = int_rows$p_value, N = int_rows$N, Clusters = int_rows$Clusters, df = int_rows$df,
  stringsAsFactors = FALSE))
capture.output({
  cat("BẢNG 4.7. Độ nhạy nhóm thu nhập thấp và kiểm định tương tác Low–Middle\n")
  cat("Các p-value mô hình Low dùng t(G-1). Tương tác dùng t(88), 89 cụm. Đặc tả chính cho phép hiệu ứng năm khác theo nhóm, khớp Bảng 4.5; đặc tả hiệu ứng năm chung là đối chiếu.\n\n")
  cat("Phần A. Kiểm tra độ nhạy nhóm Low\n")
  print(sens_print, row.names = FALSE)
  cat("\nPhần B. Kiểm định tương tác Low trừ Middle\n")
  print(interaction_print, row.names = FALSE)
}, file = file.path(table_dir, "Bang_4.7_Do_nhay_Low_va_Tuong_tac.txt"))
save(int_separate_year_model, int_common_model, int_rows_separate_year, int_rows_common_year,
     lowfits, table44, table47, time_lm, time_vcov, eff_df,
     file = file.path(handoff_dir, "Dung_GD3_outputs.RData"))

cat("Created outputs under: ", output_dir, "\n", sep = "")
cat("Bảng 4.4 rows: ", nrow(table44), "; Bảng 4.7 rows: ", nrow(table47),
    "; Figure years: ", min(eff_df$year), "–", max(eff_df$year), "\n", sep = "")
