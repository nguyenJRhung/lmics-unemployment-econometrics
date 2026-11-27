# ==============================================================================
# BỘ DỮ LIỆU BẢNG LÀM SẠCH VÀ TẠO BIẾN TRỄ (BM02 UPDATE)
# ĐỀ TÀI: CÁC YẾU TỐ VĨ MÔ LIÊN QUAN ĐẾN THẤT NGHIỆP TẠI LMICs (2015-2025)
# ==============================================================================

# ------------------------------------------------------------------------------
# 0. KHAI BÁO CÁC THƯ VIỆN CẦN THIẾT
# ------------------------------------------------------------------------------
if (!require("WDI")) install.packages("WDI")
if (!require("dplyr")) install.packages("dplyr")
if (!require("plm")) install.packages("plm")
if (!require("lmtest")) install.packages("lmtest")
if (!require("sandwich")) install.packages("sandwich")
if (!require("stargazer")) install.packages("stargazer")

library(WDI)
library(dplyr)
library(plm)
library(lmtest)
library(sandwich)
library(stargazer)

# ------------------------------------------------------------------------------
# 1. TẢI DỮ LIỆU TỪ WORLD DEVELOPMENT INDICATORS (WDI)
# Tải từ năm 2014 để làm căn cứ tính biến trễ (t-1) cho mốc 2015
# ------------------------------------------------------------------------------
data_raw <- WDI(
  country   = "all",
  indicator = c(
    Unemployment   = "SL.UEM.TOTL.ZS",     # Tỷ lệ thất nghiệp (%)
    GDP_growth     = "NY.GDP.MKTP.KD.ZG",  # Tăng trưởng GDP thực (%)
    GDP_pc         = "NY.GDP.PCAP.CD",     # GDP bình quân đầu người (USD)
    Inflation      = "FP.CPI.TOTL.ZG",     # Tỷ lệ lạm phát CPI (%)
    FDI            = "BX.KLT.DINV.WD.GD.ZS",# Đầu tư trực tiếp nước ngoài ròng (% GDP)
    Trade          = "NE.TRD.GNFS.ZS",     # Độ mở thương mại (% GDP)
    Female_LFPR    = "SL.TLF.CACT.FE.ZS",  # Tỷ lệ tham gia LLDĐ của nữ giới (%)
    Credit_private = "FS.AST.PRVT.GD.ZS"   # Tín dụng cho khu vực tư nhân (% GDP)
  ),
  start = 2014,
  end   = 2025,
  extra = TRUE
)

# ------------------------------------------------------------------------------
# 2. TIỀN XỬ LÝ VÀ LỌC PHẠM VI NGHIÊN CỨU (LMICs)
# ------------------------------------------------------------------------------
# Loại bỏ các vùng tổng hợp của World Bank & Tính Log GDP per capita
data_country <- subset(data_raw, region != "Aggregates")
data_country$log_GDP_pc <- log(data_country$GDP_pc)

# Lọc nhóm thu nhập Thấp, Trung bình thấp và Trung bình cao (LMICs)
data_lmic <- subset(
  data_country,
  income %in% c("Low income", "Lower middle income", "Upper middle income")
)

# Ép kiểu năm thành số thực (tránh lỗi Ops.factor)
data_lmic$year <- as.numeric(as.character(data_lmic$year))

# Sắp xếp lại bộ dữ liệu theo mã quốc gia và thời gian
data_lmic <- data_lmic[order(data_lmic$iso3c, data_lmic$year), ]

# ------------------------------------------------------------------------------
# 3. LÀM SẠCH DỮ LIỆU VÀ LỌC TIÊU CHÍ TIÊU CHUẨN (MẪU >= 8 NĂM QUAN SÁT)
# ------------------------------------------------------------------------------
variables <- c("Unemployment", "GDP_growth", "log_GDP_pc", "Inflation",
               "FDI", "Trade", "Female_LFPR", "Credit_private")

# Chỉ giữ các dòng không khuyết dữ liệu
data_complete <- data_lmic[complete.cases(data_lmic[, variables]), ]

# Đếm số năm quan sát đầy đủ giai đoạn 2015-2025
data_2015_2025 <- subset(data_complete, year >= 2015 & year <= 2025)
country_obs    <- table(data_2015_2025$country)
country_keep   <- names(country_obs[country_obs >= 8])

data_final <- subset(data_complete, country %in% country_keep)
data_final <- data_final[order(data_final$iso3c, data_final$year), ]

# ------------------------------------------------------------------------------
# 4. TẠO CÁC BIẾN TRỄ (LAG 1 THỜI KỲ - t-1) ĐỂ GIẢM NỘI SINH
# ------------------------------------------------------------------------------
data_final <- data_final %>%
  group_by(iso3c) %>%
  mutate(
    lag_GDP_growth     = dplyr::lag(GDP_growth, 1),
    lag_Inflation      = dplyr::lag(Inflation, 1),
    lag_FDI            = dplyr::lag(FDI, 1),
    lag_Trade          = dplyr::lag(Trade, 1),
    lag_log_GDP_pc     = dplyr::lag(log_GDP_pc, 1),
    lag_Female_LFPR    = dplyr::lag(Female_LFPR, 1),
    lag_Credit_private = dplyr::lag(Credit_private, 1)
  ) %>%
  ungroup()

# Tách riêng tập dữ liệu mẫu chính thức (2015 - 2025)
data_model_df <- subset(data_final, year >= 2015 & year <= 2025)

lag_vars <- c("lag_GDP_growth", "lag_Inflation", "lag_FDI", "lag_Trade", 
              "lag_log_GDP_pc", "lag_Female_LFPR", "lag_Credit_private")

data_model_df <- data_model_df[complete.cases(data_model_df[, c("Unemployment", lag_vars)]), ]

# Thông báo kết quả chuẩn bị dữ liệu
cat("====================================================\n")
cat("          DỮ LIỆU ĐÃ SẴN SÀNG ĐỂ CHẠY MÔ HÌNH        \n")
cat("====================================================\n")
cat("Số lượng quốc gia LMICs đạt chuẩn:", length(unique(data_model_df$iso3c)), "\n")
cat("Tổng số quan sát (Observations):", nrow(data_model_df), "\n")
cat("Khung thời gian chính thức:", min(data_model_df$year), "-", max(data_model_df$year), "\n\n")

# ------------------------------------------------------------------------------
# 5. XUẤT DỮ LIỆU CHUẨN (.RData, .CSV DẤU PHẨY UTF-8 BOM, .XLSX ĐỊNH DẠNG ĐẸP)
# ------------------------------------------------------------------------------
ghi_csv_chuan <- function(du_lieu, duong_dan_csv, row_names = FALSE) {
  dir.create(dirname(duong_dan_csv), recursive = TRUE, showWarnings = FALSE)
  tam <- tempfile(fileext = ".csv")
  write.csv(du_lieu, file = tam, row.names = row_names, fileEncoding = "UTF-8", na = "")
  noi_dung <- readBin(tam, what = "raw", n = file.info(tam)$size)
  unlink(tam)
  bom <- as.raw(c(0xEF, 0xBB, 0xBF))
  if (length(noi_dung) >= 3 && identical(noi_dung[1:3], bom)) {
    writeBin(noi_dung, duong_dan_csv)
  } else {
    writeBin(c(bom, noi_dung), duong_dan_csv)
  }
}

xuat_excel_chuan <- function(du_lieu, duong_dan_xlsx, ten_sheet = "Data") {
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    tryCatch(install.packages("openxlsx", quiet = TRUE), error = function(e) NULL)
  }
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    warning("Chưa có gói 'openxlsx'. Tạm bỏ qua xuất XLSX: ", duong_dan_xlsx)
    return(invisible(FALSE))
  }
  dir.create(dirname(duong_dan_xlsx), recursive = TRUE, showWarnings = FALSE)
  wb <- openxlsx::createWorkbook()
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Segoe UI")
  sh <- substr(gsub("[/:*?<>|]", "_", ten_sheet), 1, 31)
  df <- as.data.frame(du_lieu, stringsAsFactors = FALSE)
  openxlsx::addWorksheet(wb, sh)
  openxlsx::writeData(wb, sheet = sh, x = df, startRow = 1, startCol = 1, borders = "none")
  st_hdr <- openxlsx::createStyle(
    fontName = "Segoe UI", fontSize = 10.5, fontColour = "#FFFFFF",
    textDecoration = "bold", fgFill = "#1B365D", halign = "center",
    valign = "center", wrapText = TRUE, border = "TopBottomLeftRight", borderColour = "#2C4D75"
  )
  st_even <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#FFFFFF", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  st_odd  <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#F7FAFD", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  openxlsx::addStyle(wb, sh, st_hdr, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
  openxlsx::setRowHeights(wb, sh, rows = 1, heights = 26)
  if (nrow(df) > 0) {
    r_all <- 2:(nrow(df) + 1)
    if (any(r_all %% 2 == 0)) openxlsx::addStyle(wb, sh, st_even, rows = r_all[r_all %% 2 == 0], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
    if (any(r_all %% 2 == 1)) openxlsx::addStyle(wb, sh, st_odd,  rows = r_all[r_all %% 2 == 1], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
    openxlsx::setRowHeights(wb, sh, rows = r_all, heights = 20)
    for (j in seq_len(ncol(df))) {
      if (is.numeric(df[[j]])) {
        fmt <- if (tolower(names(df)[j]) == "year") "0" else if (all(is.na(df[[j]]) | df[[j]] == floor(df[[j]]))) "#,##0" else "0.000"
        openxlsx::addStyle(wb, sh, openxlsx::createStyle(numFmt = fmt), rows = r_all, cols = j, gridExpand = TRUE, stack = TRUE)
      }
    }
  }
  openxlsx::freezePane(wb, sh, firstRow = TRUE)
  openxlsx::addFilter(wb, sh, rows = 1, cols = seq_len(ncol(df)))
  openxlsx::setColWidths(wb, sh, cols = seq_len(ncol(df)), widths = "auto")
  openxlsx::saveWorkbook(wb, duong_dan_xlsx, overwrite = TRUE)
  invisible(TRUE)
}

save(data_model_df, file = "data_model_df.RData")
ghi_csv_chuan(data_model_df, "data_model_df.csv")
xuat_excel_chuan(data_model_df, "data_model_df.xlsx", "data_model_df")
cat(">>> Đã xuất data_model_df.RData, data_model_df.csv (chuẩn dấu phẩy UTF-8 BOM) và data_model_df.xlsx <<<\n")

