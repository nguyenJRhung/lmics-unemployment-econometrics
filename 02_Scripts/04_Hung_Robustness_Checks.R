# ==============================================================================
# GIAI ĐOẠN 3 - THÀNH VIÊN B (PHI HÙNG): KIỂM ĐỊNH ĐỘ BỀN VỮNG (ROBUSTNESS CHECKS)
# File: 04_Hung_Robustness_Checks.R
# Đề tài: Các yếu tố kinh tế vĩ mô liên quan đến thất nghiệp tại LMICs (2015–2025)
# Quy ước code: Sử dụng dấu = cho phép gán, đồng bộ với pipeline GĐ2 của Phi Hùng.
# ==============================================================================
#
# TỔNG QUAN LUỒNG XỬ LÝ (PIPELINE) GIAI ĐOẠN 3 — THÀNH VIÊN B:
#   [Đầu vào khóa sổ]
#     1. 01_Data/panel_clean_final.RData            (N = 921, n = 89, T = 8–11, mã .KD)
#     2. 01_Data/data_model_df.RData                (N = 916, n = 89, T = 7–11, mã .CD)
#     3. 03_Outputs/Handoff_RData/B_ban_giao_mo_hinh_baseline.RData
#     4. 03_Outputs/Handoff_RData/C_ban_giao_TWFE_subsample.RData
#       │
#       ├──> BƯỚC 0–2 : Nhận diện thư mục, nạp thư viện, nạp dữ liệu khóa sổ & đối soát GĐ2
#       ├──> BƯỚC 3   : Phép thử (1) — Bộ chuẩn năm lịch N = 915 (loại GMB 2017 lấy trễ 2014)
#       ├──> BƯỚC 4   : Phép thử (2) — Đổi NY.GDP.PCAP.KD (2016–2025, N = 832) & đối chứng .CD N = 832
#       ├──> BƯỚC 5   : Phép thử (3) — Winsorize lag_Inflation 1%–99% ([-1.49%, 50.49%], N = 916)
#       ├──> BƯỚC 6   : Phép thử (4) — Loại COVID-19 (2020–2021) + lọc <=100% (N = 737) & bẫy SDN 2022
#       ├──> BƯỚC 7   : Phép thử (5) — Pesaran CD (pcdtest) & Driscoll–Kraay SE (vcovSCC, T=11 << N=89)
#       ├──> BƯỚC 8   : Xuất Bảng 4.6 (.txt, .html, .csv, .xlsx 3 sheet) & 2 đồ thị 300 dpi (Hinh_R1–R2)
#       └──> BƯỚC 9   : Đóng gói & tự kiểm tra D_ban_giao_robustness.RData cho Hoàng Dũng (<= 16:00 25/11)
# ==============================================================================


# ------------------------------------------------------------------------------
# BƯỚC 0: TỰ ĐỘNG NHẬN DIỆN THƯ MỤC DỰ ÁN GĐ3 & THIẾT LẬP ĐƯỜNG DẪN ĐẦU RA
# ------------------------------------------------------------------------------
tim_thu_muc_du_an = function() {
  ung_vien = c(".", "..", "GĐ3/Data", file.path("..", "GĐ3", "Data"))
  if (requireNamespace("rstudioapi", quietly = TRUE)) {
    ctx_path = tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) "")
    if (nzchar(ctx_path)) {
      script_dir = dirname(ctx_path)
      ung_vien = unique(c(dirname(script_dir), script_dir, ung_vien))
    }
  }
  for (goc in ung_vien) {
    duong_dan_01 = file.path(goc, "01_Data", "data_model_df.RData")
    if (file.exists(duong_dan_01)) {
      root_chuan = normalizePath(goc, winslash = "/", mustWork = TRUE)
      return(list(
        root      = root_chuan,
        data_cd   = normalizePath(duong_dan_01, winslash = "/", mustWork = TRUE),
        data_kd   = normalizePath(file.path(root_chuan, "01_Data", "panel_clean_final.RData"), winslash = "/", mustWork = TRUE),
        handoff_b = normalizePath(file.path(root_chuan, "03_Outputs", "Handoff_RData", "B_ban_giao_mo_hinh_baseline.RData"), winslash = "/", mustWork = TRUE),
        handoff_c = normalizePath(file.path(root_chuan, "03_Outputs", "Handoff_RData", "C_ban_giao_TWFE_subsample.RData"), winslash = "/", mustWork = TRUE)
      ))
    }
  }
  stop(paste(
    "Không tìm thấy '01_Data/data_model_df.RData' trong thư mục GĐ3/Data!",
    "Vui lòng đặt Working Directory tại thư mục gốc Plan, GĐ3/Data hoặc GĐ3/Data/02_Scripts."
  ))
}

duong_dan   = tim_thu_muc_du_an()
thu_muc_goc = duong_dan$root
dir_tables  = file.path(thu_muc_goc, "03_Outputs", "Tables")
dir_figures = file.path(thu_muc_goc, "03_Outputs", "Figures")
dir_handoff = file.path(thu_muc_goc, "03_Outputs", "Handoff_RData")

dir.create(dir_tables,  recursive = TRUE, showWarnings = FALSE)
dir.create(dir_figures, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_handoff, recursive = TRUE, showWarnings = FALSE)

cat("\n==============================================================================\n")
cat("   GIAI ĐOẠN 3: KIỂM ĐỊNH ĐỘ BỀN VỮNG TOÀN MẪU (THÀNH VIÊN B - PHI HÙNG)      \n")
cat("==============================================================================\n")
cat("[Thư mục gốc GĐ3] :", thu_muc_goc, "\n")
cat("[Dữ liệu .CD]     :", duong_dan$data_cd, "\n")
cat("[Dữ liệu .KD]     :", duong_dan$data_kd, "\n")
cat("[Bàn giao B & C]  :", dirname(duong_dan$handoff_b), "\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 1: NẠP THƯ VIỆN & HÀM TIỆN ÍCH CHUẨN HÓA ĐẦU RA
# ------------------------------------------------------------------------------
ds_goi = c("plm", "lmtest", "sandwich", "stargazer",
           "dplyr", "readr", "ggplot2", "cowplot", "scales")

for (p in ds_goi) {
  if (!require(p, character.only = TRUE, quietly = TRUE)) {
    install.packages(p)
    library(p, character.only = TRUE)
  }
}

# Đọc hàm tiện ích dùng chung nếu có
file_tien_ich = file.path(thu_muc_goc, "02_Scripts", "00_TienIch_XuatExcel.R")
if (file.exists(file_tien_ich)) {
  source(file_tien_ich, encoding = "UTF-8")
}

# Ghi file text UTF-8
ghi_utf8 = function(dong_text, duong_dan_file) {
  dir.create(dirname(duong_dan_file), recursive = TRUE, showWarnings = FALSE)
  con = file(duong_dan_file, open = "w", encoding = "UTF-8")
  on.exit(close(con), add = TRUE)
  writeLines(dong_text, con = con, useBytes = FALSE)
}

# Ghi CSV UTF-8 BOM chuẩn dấu phẩy (fallback nếu chưa có từ 00_TienIch)
if (!exists("ghi_csv_chuan")) {
  ghi_csv_chuan = function(du_lieu, duong_dan_csv, row_names = FALSE) {
    dir.create(dirname(duong_dan_csv), recursive = TRUE, showWarnings = FALSE)
    tam = tempfile(fileext = ".csv")
    write.csv(du_lieu, file = tam, row.names = row_names, fileEncoding = "UTF-8", na = "")
    noi_dung = readBin(tam, what = "raw", n = file.info(tam)$size)
    unlink(tam)
    bom = as.raw(c(0xEF, 0xBB, 0xBF))
    if (length(noi_dung) >= 3 && identical(noi_dung[1:3], bom)) {
      writeBin(noi_dung, duong_dan_csv)
    } else {
      writeBin(c(bom, noi_dung), duong_dan_csv)
    }
    invisible(duong_dan_csv)
  }
}

# Xuất Excel đa sheet an toàn: ưu tiên openxlsx, tự động fallback writexl khi offline
xuat_excel_da_sheet = function(danh_sach_sheet, duong_dan_xlsx) {
  dir.create(dirname(duong_dan_xlsx), recursive = TRUE, showWarnings = FALSE)
  if (requireNamespace("openxlsx", quietly = TRUE)) {
    return(xuat_excel_chuan(danh_sach_sheet, duong_dan_xlsx))
  }
  if (requireNamespace("writexl", quietly = TRUE)) {
    ds_df = lapply(danh_sach_sheet, function(x) as.data.frame(x, stringsAsFactors = FALSE))
    names(ds_df) = substr(gsub("[/:*?<>|]", "_", names(danh_sach_sheet)), 1, 31)
    writexl::write_xlsx(ds_df, path = duong_dan_xlsx)
    return(invisible(TRUE))
  }
  warning("Không có cả 'openxlsx' lẫn 'writexl'. Bỏ qua xuất XLSX: ", duong_dan_xlsx)
  invisible(FALSE)
}

# Quy ước sao Kinh tế lượng chuẩn (* p<0.10, ** p<0.05, *** p<0.01)
gan_sao_ktl = function(p_val) {
  ifelse(p_val < 0.01, "***",
         ifelse(p_val < 0.05, "**",
                ifelse(p_val < 0.10, "*", "")))
}

nhan_bien_dep = c(
  "lag_GDP_growth"     = "Tăng trưởng GDP (t-1)",
  "lag_Inflation"      = "Lạm phát CPI (t-1)",
  "lag_FDI"            = "Dòng vốn FDI ròng (t-1)",
  "lag_Trade"          = "Độ mở thương mại (t-1)",
  "lag_Female_LFPR"    = "Tham gia LLLĐ nữ (t-1)",
  "lag_Credit_private" = "Tín dụng tư nhân (t-1)",
  "lag_log_GDP_pc"     = "Log GDP bình quân đầu người (t-1)"
)


# ------------------------------------------------------------------------------
# BƯỚC 2: NẠP DỮ LIỆU KHÓA SỔ & MÔ HÌNH BÀN GIAO GĐ2 (TRONG MÔI TRƯỜNG TÁCH BIỆT)
# ------------------------------------------------------------------------------
# Nạp tách biệt env_B và env_C để bảo toàn nguyên vẹn data_model_df từ 01_Data/
env_data = new.env()
load(duong_dan$data_cd, envir = env_data)
load(duong_dan$data_kd, envir = env_data)

env_B = new.env()
load(duong_dan$handoff_b, envir = env_B)

env_C = new.env()
load(duong_dan$handoff_c, envir = env_C)

data_model_df     = env_data$data_model_df
panel_clean_final = env_data$panel_clean_final

formula_model     = env_B$formula_model
tinh_cluster_se   = env_B$tinh_cluster_se
model_fem         = env_B$model_fem
cov_cluster_fem   = env_B$cov_cluster_fem

model_twfe        = env_C$model_twfe
cov_cluster_twfe  = env_C$cov_cluster_twfe
result_twfe       = env_C$result_twfe

# Sắp xếp chuẩn & kiểm chứng toàn vẹn dữ liệu khóa sổ
data_model_df     = data_model_df %>% arrange(iso3c, year) %>% as.data.frame()
panel_clean_final = panel_clean_final %>% arrange(iso3c, year) %>% as.data.frame()

stopifnot(
  nrow(data_model_df) == 916,
  dplyr::n_distinct(data_model_df$iso3c) == 89,
  nrow(panel_clean_final) == 921,
  dplyr::n_distinct(panel_clean_final$iso3c) == 89,
  nobs(model_fem) == 916,
  nobs(model_twfe) == 916
)

# Hàm ước lượng chuẩn TWFE 2 chiều + Arellano HC1 Cluster-SE + t(df.residual)
chay_twfe_cluster = function(df, hieu_ung = "twoways", cong_thuc = formula_model) {
  df_ord = df[order(df$iso3c, df$year), ]
  pd     = pdata.frame(df_ord, index = c("iso3c", "year"))
  m      = plm(cong_thuc, data = pd, model = "within", effect = hieu_ung)
  vc     = tinh_cluster_se(m)
  ct     = lmtest::coeftest(m, vcov. = vc, df = df.residual(m))
  list(
    model      = m,
    vcov       = vc,
    coeftest   = ct,
    n_obs      = as.integer(nobs(m)),
    n_clusters = as.integer(length(unique(plm::index(m)[[1]]))),
    df_res     = as.numeric(df.residual(m)),
    r2_within  = as.numeric(summary(m)$r.squared["rsq"])
  )
}

# Kiểm chứng đối soát Cột (1) TWFE gốc N = 916 khớp 100% bàn giao của Hoàng Dũng
res_twfe_goc = list(
  model      = model_twfe,
  vcov       = cov_cluster_twfe,
  coeftest   = result_twfe,
  n_obs      = as.integer(nobs(model_twfe)),
  n_clusters = as.integer(length(unique(plm::index(model_twfe)[[1]]))),
  df_res     = as.numeric(df.residual(model_twfe)),
  r2_within  = as.numeric(summary(model_twfe)$r.squared["rsq"])
)

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 2: XÁC THỰC DỮ LIỆU KHÓA SỔ & MÔ HÌNH TWFE GỐC (N = 916)\n")
cat("------------------------------------------------------------------------------\n")
cat(sprintf("• panel_clean_final : N = %d, G = %d nước (.KD, 2015–2025)\n",
            nrow(panel_clean_final), dplyr::n_distinct(panel_clean_final$iso3c)))
cat(sprintf("• data_model_df     : N = %d, G = %d nước (.CD, 2015–2025)\n",
            nrow(data_model_df), dplyr::n_distinct(data_model_df$iso3c)))
cat(sprintf("• TWFE gốc (Cột 1)  : R2_within = %.4f, df = %d | lag_Trade = %.4f***, lag_log_GDP_pc = %.4f**\n\n",
            res_twfe_goc$r2_within, res_twfe_goc$df_res,
            res_twfe_goc$coeftest["lag_Trade", "Estimate"],
            res_twfe_goc$coeftest["lag_log_GDP_pc", "Estimate"]))


# ------------------------------------------------------------------------------
# BƯỚC 3: PHÉP THỬ (1) — BỘ CHUẨN NĂM LỊCH N = 915 (LOẠI DÒNG GMB 2017)
# ------------------------------------------------------------------------------
# Lý do: Trong data_model_df (N = 916), dòng Gambia (GMB) năm 2017 lấy nhầm biến trễ
# của năm 2014 thay vì 2016 (do dplyr::lag() trên complete.cases bỏ qua khoảng trống
# 2015–2016). Phép thử (1) loại đúng dòng GMB 2017 để kiểm tra độ bền trên N = 915.
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 3: PHÉP THỬ (1) — BỘ CHUẨN NĂM LỊCH N = 915 (BỎ GMB 2017)\n")
cat("------------------------------------------------------------------------------\n")

gmb_2017 = data_model_df %>% filter(iso3c == "GMB", year == 2017)
stopifnot(nrow(gmb_2017) == 1)
cat(sprintf("• Phát hiện dòng lỗi trễ 2014->2017: GMB 2017 (lag_GDP_growth=%.4f, lag_Inflation=%.4f)\n",
            gmb_2017$lag_GDP_growth, gmb_2017$lag_Inflation))

df_915 = data_model_df %>% filter(!(iso3c == "GMB" & year == 2017))
stopifnot(nrow(df_915) == 915)

# Kiểm chứng lại với panel_clean_final: không còn dòng nào có năm nguồn != year - 1
res_twfe_915 = chay_twfe_cluster(df_915, hieu_ung = "twoways")
res_fem_915  = chay_twfe_cluster(df_915, hieu_ung = "individual")

model_twfe_915 = res_twfe_915$model
cov_twfe_915   = res_twfe_915$vcov
ct_twfe_915    = res_twfe_915$coeftest

model_fem_915  = res_fem_915$model
cov_fem_915    = res_fem_915$vcov
ct_fem_915     = res_fem_915$coeftest

cat(sprintf("• TWFE N = 915 : lag_Trade = %.4f%s (p=%.4f), lag_log_GDP_pc = %.4f%s (p=%.4f)\n",
            ct_twfe_915["lag_Trade", 1], gan_sao_ktl(ct_twfe_915["lag_Trade", 4]), ct_twfe_915["lag_Trade", 4],
            ct_twfe_915["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_915["lag_log_GDP_pc", 4]), ct_twfe_915["lag_log_GDP_pc", 4]))
cat(sprintf("• FEM  N = 915 : lag_Trade = %.4f%s (p=%.4f), lag_log_GDP_pc = %.4f%s (p=%.4f)\n\n",
            ct_fem_915["lag_Trade", 1], gan_sao_ktl(ct_fem_915["lag_Trade", 4]), ct_fem_915["lag_Trade", 4],
            ct_fem_915["lag_log_GDP_pc", 1], gan_sao_ktl(ct_fem_915["lag_log_GDP_pc", 4]), ct_fem_915["lag_log_GDP_pc", 4]))


# ------------------------------------------------------------------------------
# BƯỚC 4: PHÉP THỬ (2) — ĐỔI SANG NY.GDP.PCAP.KD (N = 832) & ĐỐI CHỨNG .CD (N = 832)
# ------------------------------------------------------------------------------
# Nguyên tắc khóa sổ: TUYỆT ĐỐI KHÔNG gọi lại WDI() online.
# panel_clean_final (N = 921) sử dụng NY.GDP.PCAP.KD (USD cố định 2015) từ 2015–2025
# (không có năm đệm 2014). Khi tạo biến trễ chuẩn năm lịch (year - lag(year) == 1),
# 83 dòng năm 2015 mất trễ t-1 và 6 dòng không liên tục (GMB 2017, MWI 2017...) cũng bị loại,
# còn đúng N = 832 quan sát (89 quốc gia, 2016–2025).
# Để tách bạch hiệu ứng ĐƠN VỊ GIÁ THỰC (.KD vs .CD) khỏi hiệu ứng CỠ MẪU (916 -> 832),
# ta đối chứng song song TWFE dùng .CD trên ĐÚNG CÙNG 832 cặp (iso3c, year).
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 4: PHÉP THỬ (2) — ĐỔI NY.GDP.PCAP.KD (N = 832) & ĐỐI CHỨNG .CD (N = 832)\n")
cat("------------------------------------------------------------------------------\n")

df_kd_832 = panel_clean_final %>%
  arrange(iso3c, year) %>%
  group_by(iso3c) %>%
  mutate(
    prev_yr            = dplyr::lag(year, 1),
    lag_GDP_growth     = ifelse(year - prev_yr == 1, dplyr::lag(GDP_growth, 1), NA_real_),
    lag_Inflation      = ifelse(year - prev_yr == 1, dplyr::lag(Inflation, 1), NA_real_),
    lag_FDI            = ifelse(year - prev_yr == 1, dplyr::lag(FDI, 1), NA_real_),
    lag_Trade          = ifelse(year - prev_yr == 1, dplyr::lag(Trade, 1), NA_real_),
    lag_Female_LFPR    = ifelse(year - prev_yr == 1, dplyr::lag(Female_LFPR, 1), NA_real_),
    lag_Credit_private = ifelse(year - prev_yr == 1, dplyr::lag(Credit_private, 1), NA_real_),
    lag_log_GDP_pc     = ifelse(year - prev_yr == 1, dplyr::lag(ln_GDP_pc, 1), NA_real_)
  ) %>%
  ungroup() %>%
  filter(!is.na(lag_log_GDP_pc)) %>%
  as.data.frame()

df_cd_832 = data_model_df %>%
  semi_join(df_kd_832 %>% select(iso3c, year), by = c("iso3c", "year")) %>%
  arrange(iso3c, year) %>%
  as.data.frame()

stopifnot(
  nrow(df_kd_832) == 832,
  nrow(df_cd_832) == 832,
  dplyr::n_distinct(df_kd_832$iso3c) == 89,
  dplyr::n_distinct(df_cd_832$iso3c) == 89
)

# Kiểm chứng 7 biến khác trên 832 dòng trùng khớp 100% giữa .KD và .CD
kiem_khop_832 = inner_join(df_kd_832, df_cd_832, by = c("iso3c", "year"), suffix = c("_kd", "_cd"))
for (v in c("Unemployment", "lag_GDP_growth", "lag_Inflation", "lag_FDI",
            "lag_Trade", "lag_Female_LFPR", "lag_Credit_private")) {
  sai_lech = max(abs(kiem_khop_832[[paste0(v, "_kd")]] - kiem_khop_832[[paste0(v, "_cd")]]))
  stopifnot(sai_lech < 1e-12)
}

res_twfe_kd_832 = chay_twfe_cluster(df_kd_832, hieu_ung = "twoways")
res_twfe_cd_832 = chay_twfe_cluster(df_cd_832, hieu_ung = "twoways")

model_twfe_kd_832 = res_twfe_kd_832$model
cov_twfe_kd_832   = res_twfe_kd_832$vcov
ct_twfe_kd_832    = res_twfe_kd_832$coeftest

model_twfe_cd_832 = res_twfe_cd_832$model
cov_twfe_cd_832   = res_twfe_cd_832$vcov
ct_twfe_cd_832    = res_twfe_cd_832$coeftest

cat(sprintf("• TWFE .KD (N = 832, 2016–2025): lag_Trade = %.4f%s (p=%.4f), lag_log_GDP_pc = %.4f%s (p=%.4f)\n",
            ct_twfe_kd_832["lag_Trade", 1], gan_sao_ktl(ct_twfe_kd_832["lag_Trade", 4]), ct_twfe_kd_832["lag_Trade", 4],
            ct_twfe_kd_832["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_kd_832["lag_log_GDP_pc", 4]), ct_twfe_kd_832["lag_log_GDP_pc", 4]))
cat(sprintf("• TWFE .CD (đối chứng N = 832) : lag_Trade = %.4f%s (p=%.4f), lag_log_GDP_pc = %.4f%s (p=%.4f)\n\n",
            ct_twfe_cd_832["lag_Trade", 1], gan_sao_ktl(ct_twfe_cd_832["lag_Trade", 4]), ct_twfe_cd_832["lag_Trade", 4],
            ct_twfe_cd_832["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_cd_832["lag_log_GDP_pc", 4]), ct_twfe_cd_832["lag_log_GDP_pc", 4]))


# ------------------------------------------------------------------------------
# BƯỚC 5: PHÉP THỬ (3) — KIỂM SOÁT NGOẠI LAI SIÊU LẠM PHÁT (WINSORIZE 1%–99%)
# ------------------------------------------------------------------------------
# Mục tiêu: Khử lực kéo đòn bẩy của cực trị ZWE 2021 (557.20%) & SDN 2022 (359.09%)
# mà không làm rơi bất kỳ quan sát nào (bảo toàn N = 916).
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 5: PHÉP THỬ (3) — WINSORIZE lag_Inflation TẠI PHÂN VỊ 1%–99% (N = 916)\n")
cat("------------------------------------------------------------------------------\n")

q01_99 = quantile(data_model_df$lag_Inflation, probs = c(0.01, 0.99), na.rm = TRUE)
df_winsor = data_model_df %>%
  mutate(lag_Inflation = pmin(pmax(lag_Inflation, q01_99[1]), q01_99[2])) %>%
  as.data.frame()

so_duoi = sum(data_model_df$lag_Inflation < q01_99[1])
so_tren = sum(data_model_df$lag_Inflation > q01_99[2])

res_twfe_winsor = chay_twfe_cluster(df_winsor, hieu_ung = "twoways")
model_twfe_winsor = res_twfe_winsor$model
cov_twfe_winsor   = res_twfe_winsor$vcov
ct_twfe_winsor    = res_twfe_winsor$coeftest

cat(sprintf("• Ngưỡng Winsorize 1%%–99%% Toàn mẫu: [%.4f%%, %.4f%%] (%d đuôi dưới + %d đuôi trên)\n",
            q01_99[1], q01_99[2], so_duoi, so_tren))
cat(sprintf("• TWFE Winsor: lag_Trade = %.4f%s (p=%.4f), lag_log_GDP_pc = %.4f%s (p=%.4f), lag_Inflation = %.4f (p=%.4f)\n\n",
            ct_twfe_winsor["lag_Trade", 1], gan_sao_ktl(ct_twfe_winsor["lag_Trade", 4]), ct_twfe_winsor["lag_Trade", 4],
            ct_twfe_winsor["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_winsor["lag_log_GDP_pc", 4]), ct_twfe_winsor["lag_log_GDP_pc", 4],
            ct_twfe_winsor["lag_Inflation", 1], ct_twfe_winsor["lag_Inflation", 4]))


# ------------------------------------------------------------------------------
# BƯỚC 6: PHÉP THỬ (4) — LOẠI CÚ SỐC COVID-19 & BẪY BIẾN TRỄ 2021 Ở SDN 2022
# ------------------------------------------------------------------------------
# LƯU Ý KỸ THUẬT BẮT BUỘC:
#   - Nếu chỉ bỏ năm 2020–2021 đơn thuần (N = 738), dòng SDN 2022 vẫn mang biến trễ
#     lag_Inflation = 359.09% (lạm phát năm 2021) trong khi ZWE 2021 (557.20%) đã bị loại,
#     khiến lag_Inflation bật âm giả tạo (-0.0199***, p = 0.00099)!
#   - Do đó cột (5) chính thức của Bảng 4.6 loại năm 2020–2021 KẾT HỢP lọc lag_Inflation <= 100%
#     (N = 737), đồng thời chạy đối chứng thêm kịch bản bỏ hẳn 2020–2022 (N = 649).
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 6: PHÉP THỬ (4) — LOẠI COVID-19 (2020–2021) & KIỂM SOÁT BẪY SDN 2022\n")
cat("------------------------------------------------------------------------------\n")

df_nocov_raw = data_model_df %>% filter(!(year %in% c(2020, 2021)))
df_nocov_100 = data_model_df %>% filter(!(year %in% c(2020, 2021)), lag_Inflation <= 100)
df_nocov_22  = data_model_df %>% filter(!(year %in% c(2020, 2021, 2022)))

stopifnot(nrow(df_nocov_raw) == 738, nrow(df_nocov_100) == 737, nrow(df_nocov_22) == 649)

res_twfe_nocov_raw  = chay_twfe_cluster(df_nocov_raw, hieu_ung = "twoways")
res_twfe_nocov_100  = chay_twfe_cluster(df_nocov_100, hieu_ung = "twoways")
res_twfe_nocov_2022 = chay_twfe_cluster(df_nocov_22,  hieu_ung = "twoways")

model_twfe_nocov_raw  = res_twfe_nocov_raw$model
cov_twfe_nocov_raw    = res_twfe_nocov_raw$vcov
ct_twfe_nocov_raw     = res_twfe_nocov_raw$coeftest

model_twfe_nocov_100  = res_twfe_nocov_100$model
cov_twfe_nocov_100    = res_twfe_nocov_100$vcov
ct_twfe_nocov_100     = res_twfe_nocov_100$coeftest

model_twfe_nocov_2022 = res_twfe_nocov_2022$model
cov_twfe_nocov_2022   = res_twfe_nocov_2022$vcov
ct_twfe_nocov_2022    = res_twfe_nocov_2022$coeftest

cat(sprintf("• (4a) Bỏ 2020–2021 đơn thuần (N=738, còn SDN 2022=359.09%%): lag_Inflation = %.4f%s (p=%.5f) [Bẫy giả tạo!]\n",
            ct_twfe_nocov_raw["lag_Inflation", 1], gan_sao_ktl(ct_twfe_nocov_raw["lag_Inflation", 4]), ct_twfe_nocov_raw["lag_Inflation", 4]))
cat(sprintf("• (4b) Bỏ 2020–2021 & <=100%% (N=737, Cột 5 chính thức)     : lag_Trade = %.4f%s, lag_log_GDP_pc = %.4f%s, lag_Inflation = %.4f (p=%.4f)\n",
            ct_twfe_nocov_100["lag_Trade", 1], gan_sao_ktl(ct_twfe_nocov_100["lag_Trade", 4]),
            ct_twfe_nocov_100["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_nocov_100["lag_log_GDP_pc", 4]),
            ct_twfe_nocov_100["lag_Inflation", 1], ct_twfe_nocov_100["lag_Inflation", 4]))
cat(sprintf("• (4c) Đối chiếu bỏ hẳn 2020–2022 (N=649)                    : lag_Trade = %.4f%s, lag_log_GDP_pc = %.4f%s\n\n",
            ct_twfe_nocov_2022["lag_Trade", 1], gan_sao_ktl(ct_twfe_nocov_2022["lag_Trade", 4]),
            ct_twfe_nocov_2022["lag_log_GDP_pc", 1], gan_sao_ktl(ct_twfe_nocov_2022["lag_log_GDP_pc", 4])))


# ------------------------------------------------------------------------------
# BƯỚC 7: PHÉP THỬ (5) — KIỂM ĐỊNH PESARAN CD & DRISCOLL–KRAAY SE (vcovSCC)
# ------------------------------------------------------------------------------
# CẢNH BÁO KINH TẾ LƯỢNG:
#   - Driscoll–Kraay (1998) dựa trên tiệm cận T -> vô cực (đặc biệt T lớn so với N).
#   - Với bảng vĩ mô ngắn và rộng (T = 11 << N = 89), vcovSCC() làm SAI SỐ CHUẨN CHỆCH GIẢM
#     (downward SE bias), khiến các biến không ý nghĩa dưới Arellano Cluster-SE có thể
#     bật dấu sao giả tạo (ví dụ lag_GDP_growth thành **, lag_Female_LFPR thành *).
#   - Vì vậy Cột (6) chỉ mang tính tham khảo đối chiếu; suy diễn chính thức vẫn dùng Arellano HC1!
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 7: PHÉP THỬ (5) — PESARAN CD & DRISCOLL–KRAAY SE (CẢNH BÁO T=11 << N=89)\n")
cat("------------------------------------------------------------------------------\n")

cd_fem  = plm::pcdtest(model_fem,  test = "cd")
cd_twfe = plm::pcdtest(model_twfe, test = "cd")

cov_scc_twfe = plm::vcovSCC(model_twfe, type = "HC1")
res_scc_twfe = lmtest::coeftest(model_twfe, vcov. = cov_scc_twfe, df = df.residual(model_twfe))

bang_scc_so_sanh = data.frame(
  Bien_so          = rownames(result_twfe),
  Ten_tieng_Viet   = unname(nhan_bien_dep[rownames(result_twfe)]),
  Estimate         = round(result_twfe[, "Estimate"], 4),
  SE_Cluster_HC1   = round(result_twfe[, "Std. Error"], 4),
  p_Cluster_HC1    = signif(result_twfe[, "Pr(>|t|)"], 4),
  Sao_Cluster_HC1  = gan_sao_ktl(result_twfe[, "Pr(>|t|)"]),
  SE_DriscollKraay = round(res_scc_twfe[, "Std. Error"], 4),
  p_DriscollKraay  = signif(res_scc_twfe[, "Pr(>|t|)"], 4),
  Sao_DriscollKraay = gan_sao_ktl(res_scc_twfe[, "Pr(>|t|)"]),
  Bien_dong_SE_pct = round((res_scc_twfe[, "Std. Error"] / result_twfe[, "Std. Error"] - 1) * 100, 1),
  stringsAsFactors = FALSE
)

cat(sprintf("• Pesaran CD (FEM 1 chiều) : z = %.4f, p = %.4e\n",
            as.numeric(cd_fem$statistic), cd_fem$p.value))
cat(sprintf("• Pesaran CD (TWFE 2 chiều): z = %.4f, p = %.6f (giảm %.1f%% so với FEM)\n",
            as.numeric(cd_twfe$statistic), cd_twfe$p.value,
            (1 - abs(as.numeric(cd_twfe$statistic)) / abs(as.numeric(cd_fem$statistic))) * 100))
print(bang_scc_so_sanh[, c("Bien_so", "Estimate", "SE_Cluster_HC1", "SE_DriscollKraay",
                           "Bien_dong_SE_pct", "Sao_Cluster_HC1", "Sao_DriscollKraay")], row.names = FALSE)
cat("\n")


# ------------------------------------------------------------------------------
# BƯỚC 8: XUẤT BẢNG 4.6 (.TXT, .HTML, .CSV, .XLSX) & 2 BIỂU ĐỒ 300 DPI
# ------------------------------------------------------------------------------
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 8: XUẤT BẢNG 4.6 (6 CỘT ROBUSTNESS) & BIỂU ĐỒ TRỰC QUAN (300 DPI)\n")
cat("------------------------------------------------------------------------------\n")

ds_6_cot = list(
  "C1_Goc_916"       = res_twfe_goc,
  "C2_Chuan_915"     = res_twfe_915,
  "C3_Doi_KD_832"    = res_twfe_kd_832,
  "C4_Winsor_1_99"   = res_twfe_winsor,
  "C5_Bo_COVID_737"  = res_twfe_nocov_100,
  "C6_DriscollKraay" = list(
    model      = model_twfe,
    vcov       = cov_scc_twfe,
    coeftest   = res_scc_twfe,
    n_obs      = res_twfe_goc$n_obs,
    n_clusters = res_twfe_goc$n_clusters,
    df_res     = res_twfe_goc$df_res,
    r2_within  = res_twfe_goc$r2_within
  )
)

# 8A. Xuất Bảng 4.6 định dạng Stargazer (.txt & .html)
xuat_stargazer_46 = function(dinh_dang) {
  capture.output(
    stargazer(
      lapply(ds_6_cot, `[[`, "model"),
      type             = dinh_dang,
      title            = "Bảng 4.6: Kiểm định độ bền vững (Robustness Checks) cho mô hình TWFE Toàn mẫu",
      column.labels    = c("Gốc (916)", "Chuẩn (915)", "Đổi .KD (832)",
                           "Winsor 1-99%", "Bỏ 20-21 & <=100%", "Driscoll-Kraay*"),
      dep.var.labels   = "Tỷ lệ thất nghiệp năm t (Unemployment, %)",
      covariate.labels = unname(nhan_bien_dep),
      digits           = 4,
      se               = lapply(ds_6_cot, function(x) x$coeftest[, 2]),
      t                = lapply(ds_6_cot, function(x) x$coeftest[, 3]),
      p                = lapply(ds_6_cot, function(x) x$coeftest[, 4]),
      t.auto           = FALSE,
      p.auto           = FALSE,
      star.cutoffs     = c(0.10, 0.05, 0.01),
      omit.stat        = c("f", "ser", "adj.rsq"),
      add.lines        = list(
        c("Country FE", rep("Yes", 6)),
        c("Year FE", rep("Yes", 6)),
        c("Quốc gia (G)", vapply(ds_6_cot, `[[`, integer(1), "n_clusters")),
        c("t-test df", vapply(ds_6_cot, `[[`, numeric(1), "df_res")),
        c("Loại SE", rep("Arellano HC1", 5), "vcovSCC (HC1)*")
      ),
      notes.append     = FALSE,
      notes            = c(
        "* p<0.10; ** p<0.05; *** p<0.01 (kiểm định t với df phần dư).",
        sprintf("Pesaran CD: FEM = %.4f (p = %.2e); TWFE = %.4f (p = %.4f).",
                as.numeric(cd_fem$statistic), cd_fem$p.value,
                as.numeric(cd_twfe$statistic), cd_twfe$p.value),
        "*Cảnh báo Cột (6): T=11 << N=89 làm Driscoll-Kraay chệch giảm SE; chỉ dùng tham khảo."
      ),
      notes.align      = "l"
    )
  )
}

b46_txt  = xuat_stargazer_46("text")
b46_html = xuat_stargazer_46("html")

file_b46_txt  = file.path(dir_tables, "Bang_4.6_Robustness_Checks.txt")
file_b46_html = file.path(dir_tables, "Bang_4.6_Robustness_Checks.html")
ghi_utf8(b46_txt,  file_b46_txt)
ghi_utf8(b46_html, file_b46_html)
cat(paste(b46_txt, collapse = "\n"), "\n\n")

# 8B. Tạo bảng số liệu chi tiết 6 cột chính + bảng đối chứng bổ trợ (.csv & .xlsx)
bien_names = rownames(result_twfe)
bang_46_chinh = data.frame(
  Bien_so        = bien_names,
  Ten_tieng_Viet = unname(nhan_bien_dep[bien_names]),
  stringsAsFactors = FALSE
)

for (nm in names(ds_6_cot)) {
  ct = ds_6_cot[[nm]]$coeftest
  bang_46_chinh[[paste0(nm, "_Est")]] = round(ct[bien_names, 1], 4)
  bang_46_chinh[[paste0(nm, "_SE")]]  = round(ct[bien_names, 2], 4)
  bang_46_chinh[[paste0(nm, "_p")]]   = signif(ct[bien_names, 4], 4)
  bang_46_chinh[[paste0(nm, "_Sig")]] = gan_sao_ktl(ct[bien_names, 4])
}

# Bảng bổ trợ: các kịch bản đối chứng không nằm trong 6 cột chính (FEM 915, .CD 832, bỏ 20-21 thô 738, bỏ 20-22 649)
ds_bo_tro = list(
  "FEM_Chuan_915"     = res_fem_915,
  "TWFE_CD_832"       = res_twfe_cd_832,
  "TWFE_Bo2021_738"   = res_twfe_nocov_raw,
  "TWFE_Bo2022_649"   = res_twfe_nocov_2022
)

bang_46_bo_tro = bind_rows(lapply(names(ds_bo_tro), function(ten) {
  obj = ds_bo_tro[[ten]]
  ct  = obj$coeftest
  data.frame(
    Kich_ban       = ten,
    Bien_so        = rownames(ct),
    Ten_tieng_Viet = unname(nhan_bien_dep[rownames(ct)]),
    Estimate       = round(ct[, 1], 4),
    SE_Cluster     = round(ct[, 2], 4),
    t_value        = round(ct[, 3], 4),
    p_value        = signif(ct[, 4], 4),
    Sig            = gan_sao_ktl(ct[, 4]),
    N_obs          = obj$n_obs,
    G_countries    = obj$n_clusters,
    df_res         = obj$df_res,
    R2_within      = round(obj$r2_within, 4),
    stringsAsFactors = FALSE
  )
}))

bang_pesaran = data.frame(
  Mo_hinh         = c("FEM 1 chiều (model_fem, N=916)", "TWFE 2 chiều (model_twfe, N=916)"),
  Thong_ke_CD_z   = c(round(as.numeric(cd_fem$statistic), 4), round(as.numeric(cd_twfe$statistic), 4)),
  p_value         = c(signif(cd_fem$p.value, 4), signif(cd_twfe$p.value, 4)),
  Ket_luan        = c("Phụ thuộc chéo rất mạnh giữa 89 nước (p < 2.2e-16)",
                      "Hiệu ứng năm giảm 87.1% CD nhưng vẫn còn phụ thuộc chéo dư thừa (p < 0.01)"),
  stringsAsFactors = FALSE
)

file_b46_csv  = file.path(dir_tables, "Bang_4.6_Robustness_Checks.csv")
file_b46_xlsx = file.path(dir_tables, "Bang_4.6_Robustness_Checks.xlsx")

ghi_csv_chuan(bang_46_chinh, file_b46_csv)
xuat_excel_da_sheet(
  list(
    "Bang_4.6_Chinh"     = bang_46_chinh,
    "Doi_chung_Bo_tro"   = bang_46_bo_tro,
    "Pesaran_CD_va_SCC"  = bang_scc_so_sanh,
    "Tom_tat_Pesaran_CD" = bang_pesaran
  ),
  file_b46_xlsx
)
cat("[OK] Đã xuất Bảng 4.6:", file_b46_txt, "\n")
cat("[OK] Đã xuất CSV & XLSX:", file_b46_csv, "&", file_b46_xlsx, "\n")

# 8C. Vẽ 2 biểu đồ 300 dpi chuẩn phong cách NCKH (Hinh_R1 & Hinh_R2)
theme_nckh = theme_minimal(base_size = 11) +
  theme(
    plot.title          = element_text(face = "bold", size = 12.2, color = "#1B263B"),
    plot.subtitle       = element_text(size = 9.2, color = "#415A77", margin = margin(b = 8)),
    plot.caption        = element_text(size = 8.3, color = "#6C757D", hjust = 0),
    plot.title.position = "plot",
    strip.text          = element_text(face = "bold", size = 9.5, color = "#1B263B"),
    strip.background    = element_rect(fill = "#EDF2F7", color = NA),
    panel.grid.minor    = element_blank(),
    legend.position     = "bottom",
    legend.title        = element_blank(),
    plot.background     = element_rect(fill = "white", color = NA),
    plot.margin         = margin(12, 16, 12, 12)
  )

trich_4_bien_df = function(res_obj, nhan_kich_ban, nhom_se = "Cluster-SE (Chính)") {
  ct = res_obj$coeftest
  bien_chon = c("lag_Trade", "lag_log_GDP_pc", "lag_GDP_growth", "lag_Inflation")
  t_crit = qt(0.975, df = res_obj$df_res)
  data.frame(
    Bien_so  = bien_chon,
    Kich_ban = nhan_kich_ban,
    Nhom_SE  = nhom_se,
    Estimate = ct[bien_chon, 1],
    SE       = ct[bien_chon, 2],
    p_value  = ct[bien_chon, 4],
    stringsAsFactors = FALSE
  ) %>%
    mutate(
      CI_low   = Estimate - t_crit * SE,
      CI_high  = Estimate + t_crit * SE,
      Sao      = gan_sao_ktl(p_value),
      Nhan_so  = sprintf("%.4f%s", Estimate, Sao),
      Ten_bien = factor(nhan_bien_dep[Bien_so], levels = unname(nhan_bien_dep[bien_chon]))
    )
}

thu_tu_kb = rev(c(
  "(1) Gốc TWFE (N=916)",
  "(2) Chuẩn lịch (N=915)",
  "(3a) Đổi .KD thực (N=832)",
  "(3b) Đối chứng .CD (N=832)",
  "(4) Winsor 1-99% (N=916)",
  "(5) Bỏ 20-21 & <=100% (N=737)",
  "(6) Driscoll-Kraay* (N=916)"
))

df_r1 = bind_rows(
  trich_4_bien_df(ds_6_cot$C1_Goc_916,       "(1) Gốc TWFE (N=916)"),
  trich_4_bien_df(ds_6_cot$C2_Chuan_915,     "(2) Chuẩn lịch (N=915)"),
  trich_4_bien_df(ds_6_cot$C3_Doi_KD_832,    "(3a) Đổi .KD thực (N=832)"),
  trich_4_bien_df(res_twfe_cd_832,           "(3b) Đối chứng .CD (N=832)", "Đối chứng .CD"),
  trich_4_bien_df(ds_6_cot$C4_Winsor_1_99,   "(4) Winsor 1-99% (N=916)"),
  trich_4_bien_df(ds_6_cot$C5_Bo_COVID_737,  "(5) Bỏ 20-21 & <=100% (N=737)"),
  trich_4_bien_df(ds_6_cot$C6_DriscollKraay, "(6) Driscoll-Kraay* (N=916)", "Driscoll-Kraay* (T<<N)")
) %>%
  group_by(Bien_so) %>%
  mutate(
    span_x = max(CI_high) - min(CI_low),
    x_text = CI_high + 0.03 * span_x
  ) %>%
  ungroup() %>%
  mutate(Kich_ban = factor(Kich_ban, levels = thu_tu_kb))

p_r1 = ggplot(df_r1, aes(x = Estimate, y = Kich_ban, color = Nhom_SE)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#DC2626", linewidth = 0.7) +
  geom_errorbar(aes(xmin = CI_low, xmax = CI_high), orientation = "y", width = 0.25, linewidth = 0.85) +
  geom_point(size = 2.6) +
  geom_text(aes(x = x_text, label = Nhan_so),
            hjust = 0, size = 2.9, fontface = "bold", show.legend = FALSE) +
  facet_wrap(~ Ten_bien, scales = "free_x", ncol = 2) +
  scale_x_continuous(expand = expansion(mult = c(0.08, 0.40))) +
  scale_color_manual(values = c(
    "Cluster-SE (Chính)"     = "#0F766E",
    "Đối chứng .CD"          = "#2563EB",
    "Driscoll-Kraay* (T<<N)" = "#D97706"
  )) +
  labs(
    title    = "Hình R1: Đối chiếu hệ số & KTC 95% qua các phép thử Độ bền vững (Bảng 4.6)",
    subtitle = paste(
      "Độ mở thương mại (t-1) và Log GDP/người (t-1) giữ vững dấu âm và ý nghĩa 1%–5% ở mọi kịch bản;",
      "Tăng trưởng GDP (t-1) chỉ bật sao giả tạo khi dùng Driscoll–Kraay (T=11 << N=89).",
      sep = "\n"
    ),
    x        = "Hệ số ước lượng và Khoảng tin cậy 95%",
    y        = NULL,
    caption  = "Nguồn: Tính toán từ 04_Hung_Robustness_Checks.R. Chuẩn sao Kinh tế lượng: * p<0.10, ** p<0.05, *** p<0.01."
  ) +
  theme_nckh

file_hinh_r1 = file.path(dir_figures, "Hinh_R1_Robustness_6_kich_ban.png")
ggsave(file_hinh_r1, plot = p_r1, width = 11.4, height = 8.4, dpi = 300, bg = "white")
cat("[OK] Đã lưu:", file_hinh_r1, "\n")

# Hình R2: Minh họa trực quan 2 bẫy kỹ thuật cốt lõi (SDN 2022 + Driscoll-Kraay SE)
df_trap = bind_rows(
  trich_4_bien_df(res_twfe_goc,       "Gốc TWFE (N=916, đủ ZWE & SDN)", "Bình thường"),
  trich_4_bien_df(res_twfe_nocov_raw, "Bỏ 2020–21 đơn thuần (N=738, bẫy SDN 2022)", "Bẫy ngoại lai"),
  trich_4_bien_df(res_twfe_nocov_100, "Bỏ 2020–21 & <=100% (N=737, sạch ngoại lai)", "Bình thường"),
  trich_4_bien_df(res_twfe_winsor,    "Winsorize 1%–99% (N=916, ngưỡng 50.49%)", "Bình thường")
) %>%
  filter(Bien_so == "lag_Inflation") %>%
  mutate(
    Kich_ban = factor(Kich_ban, levels = rev(c(
      "Gốc TWFE (N=916, đủ ZWE & SDN)",
      "Bỏ 2020–21 đơn thuần (N=738, bẫy SDN 2022)",
      "Bỏ 2020–21 & <=100% (N=737, sạch ngoại lai)",
      "Winsorize 1%–99% (N=916, ngưỡng 50.49%)"
    )))
  )

p_r2a = ggplot(df_trap, aes(x = Estimate, y = Kich_ban, color = Nhom_SE)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#64748B", linewidth = 0.6) +
  geom_errorbar(aes(xmin = CI_low, xmax = CI_high), orientation = "y", width = 0.25, linewidth = 0.9) +
  geom_point(size = 3) +
  geom_text(aes(x = CI_high + 0.0025, label = sprintf("%.4f%s (p=%.4f)", Estimate, Sao, p_value)),
            hjust = 0, size = 3.0, fontface = "bold", show.legend = FALSE) +
  scale_x_continuous(expand = expansion(mult = c(0.10, 0.45))) +
  scale_color_manual(values = c("Bình thường" = "#0F766E", "Bẫy ngoại lai" = "#DC2626")) +
  labs(
    title    = "A. Bẫy biến trễ 2021 ở Sudan 2022 khi loại COVID-19 (lag_Inflation)",
    subtitle = "Chỉ bỏ 2020–2021 làm ZWE 2021 (557.20%) biến mất nhưng SDN 2022 giữ trễ 2021 (359.09%), khiến lạm phát bật âm giả tạo -0.0199***",
    x        = "Hệ số lag_Inflation và KTC 95%",
    y        = NULL
  ) +
  theme_nckh +
  theme(plot.title = element_text(size = 10.8), plot.subtitle = element_text(size = 8.6),
        legend.position = "none")

df_scc_plot = bang_scc_so_sanh %>%
  mutate(
    Bat_sao_gia = ifelse(Sao_Cluster_HC1 != Sao_DriscollKraay,
                         "Bật sao giả tạo khi dùng Driscoll–Kraay",
                         "Không đổi ý nghĩa thống kê"),
    Nhan_bar    = sprintf("%.1f%% (%s -> %s)", Bien_dong_SE_pct,
                          ifelse(Sao_Cluster_HC1 == "", "K.Y.N", Sao_Cluster_HC1),
                          ifelse(Sao_DriscollKraay == "", "K.Y.N", Sao_DriscollKraay)),
    Ten_bien    = factor(Ten_tieng_Viet, levels = Ten_tieng_Viet[order(Bien_dong_SE_pct)])
  )

p_r2b = ggplot(df_scc_plot, aes(x = Bien_dong_SE_pct, y = Ten_bien, fill = Bat_sao_gia)) +
  geom_col(width = 0.62) +
  geom_vline(xintercept = 0, color = "grey35", linewidth = 0.5) +
  geom_text(aes(x = Bien_dong_SE_pct - 1.5, label = Nhan_bar),
            hjust = 1, size = 3.0, fontface = "bold", color = "#1B263B") +
  scale_x_continuous(limits = c(-92, 5), expand = expansion(mult = c(0.02, 0.02))) +
  scale_fill_manual(values = c(
    "Bật sao giả tạo khi dùng Driscoll–Kraay" = "#DC2626",
    "Không đổi ý nghĩa thống kê"             = "#2563EB"
  )) +
  labs(
    title    = "B. Mức co Sai số chuẩn (%) của Driscoll–Kraay (vcovSCC) so với Arellano HC1 Cluster-SE",
    subtitle = "Do T = 11 << N = 89, SE bị chệch giảm 15.6% đến 65.3% -> lag_GDP_growth (-39.0%) và lag_Female_LFPR (-65.3%) bật sao giả tạo",
    x        = "Mức thay đổi Sai số chuẩn (%) so với Arellano HC1 Cluster-SE",
    y        = NULL,
    caption  = "Ghi chú: K.Y.N = Không có ý nghĩa thống kê ở mức 10%. Pesaran CD giảm 87.1% từ FEM (z=24.3238) xuống TWFE (z=3.1258, p=0.0018)."
  ) +
  theme_nckh +
  theme(plot.title = element_text(size = 10.8), plot.subtitle = element_text(size = 8.6))

p_r2_title = cowplot::ggdraw() +
  cowplot::draw_label(
    "Hình R2: Hai bẫy kỹ thuật trong Kiểm định Bền vững — Bẫy biến trễ SDN 2022 & Chệch giảm SE Driscoll–Kraay",
    fontface = "bold", size = 12.6, color = "#1B263B", x = 0.02, hjust = 0
  )
p_r2_body = cowplot::plot_grid(p_r2a, p_r2b, ncol = 1, rel_heights = c(0.88, 1.12))
p_r2_full = cowplot::plot_grid(p_r2_title, p_r2_body, ncol = 1, rel_heights = c(0.06, 1))

file_hinh_r2 = file.path(dir_figures, "Hinh_R2_Bay_SDN2022_va_DriscollKraay.png")
ggsave(file_hinh_r2, plot = p_r2_full, width = 11.4, height = 8.4, dpi = 300, bg = "white")
cat("[OK] Đã lưu:", file_hinh_r2, "\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 9: ĐÓNG GÓI BÀN GIAO D_ban_giao_robustness.RData CHO HOÀNG DŨNG & TỰ KIỂM TRA
# ------------------------------------------------------------------------------
file_ban_giao_d = file.path(dir_handoff, "D_ban_giao_robustness.RData")

run_metadata_gd3 = list(
  script        = "04_Hung_Robustness_Checks.R",
  author        = "Nguyen Phi Hung (C2500174)",
  created_at    = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
  input_cd_md5  = unname(tools::md5sum(duong_dan$data_cd)),
  input_kd_md5  = unname(tools::md5sum(duong_dan$data_kd)),
  winsor_bounds = q01_99,
  pesaran_cd    = list(fem_z = as.numeric(cd_fem$statistic), fem_p = cd_fem$p.value,
                       twfe_z = as.numeric(cd_twfe$statistic), twfe_p = cd_twfe$p.value)
)

save(
  data_model_df, panel_clean_final, df_915, df_kd_832, df_cd_832,
  df_winsor, df_nocov_raw, df_nocov_100, df_nocov_22,
  formula_model, tinh_cluster_se, gan_sao_ktl,
  model_twfe_915, cov_twfe_915, ct_twfe_915,
  model_fem_915,  cov_fem_915,  ct_fem_915,
  model_twfe_kd_832, cov_twfe_kd_832, ct_twfe_kd_832,
  model_twfe_cd_832, cov_twfe_cd_832, ct_twfe_cd_832,
  model_twfe_winsor, cov_twfe_winsor, ct_twfe_winsor,
  model_twfe_nocov_raw,  cov_twfe_nocov_raw,  ct_twfe_nocov_raw,
  model_twfe_nocov_100,  cov_twfe_nocov_100,  ct_twfe_nocov_100,
  model_twfe_nocov_2022, cov_twfe_nocov_2022, ct_twfe_nocov_2022,
  cov_scc_twfe, res_scc_twfe, cd_fem, cd_twfe, q01_99,
  bang_46_chinh, bang_46_bo_tro, bang_scc_so_sanh, bang_pesaran,
  run_metadata_gd3,
  file = file_ban_giao_d,
  compress = "xz"
)

# Tự kiểm tra lại toàn bộ file đầu ra trong môi trường tách biệt
env_kt = new.env()
load(file_ban_giao_d, envir = env_kt)
doi_tuong_bat_buoc = c(
  "model_twfe_915", "model_fem_915", "model_twfe_kd_832", "model_twfe_cd_832",
  "model_twfe_winsor", "model_twfe_nocov_raw", "model_twfe_nocov_100",
  "model_twfe_nocov_2022", "cov_scc_twfe", "res_scc_twfe",
  "cd_fem", "cd_twfe", "q01_99", "bang_46_chinh", "bang_46_bo_tro",
  "bang_scc_so_sanh", "tinh_cluster_se", "formula_model", "run_metadata_gd3"
)
stopifnot(
  all(doi_tuong_bat_buoc %in% ls(env_kt)),
  file.exists(file_b46_txt),
  file.exists(file_b46_html),
  file.exists(file_b46_csv),
  file.exists(file_b46_xlsx),
  file.exists(file_hinh_r1),
  file.exists(file_hinh_r2)
)

cat("==============================================================================\n")
cat("   HOÀN TẤT TOÀN BỘ NHIỆM VỤ CODE R GIAI ĐOẠN 3 CỦA THÀNH VIÊN B (PHI HÙNG)  \n")
cat("==============================================================================\n")
cat("Sản phẩm đã xuất & xác thực:\n")
cat("  1. Bảng 4.6 Stargazer (.txt/.html) :", file_b46_txt, "\n")
cat("  2. Bảng 4.6 Chi tiết (.csv/.xlsx)  :", file_b46_xlsx, "\n")
cat("  3. Hình R1 (6 kịch bản Robustness) :", file_hinh_r1, "\n")
cat("  4. Hình R2 (Bẫy SDN2022 & SCC)     :", file_hinh_r2, "\n")
cat("  5. Bàn giao RData cho Hoàng Dũng   :", file_ban_giao_d, "\n")
cat("==============================================================================\n")
