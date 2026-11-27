# ==============================================================================
# QUY TRÌNH TINH GỌN DỮ LIỆU BẢNG WDI - GIAI ĐOẠN 1 (THÀNH VIÊN A)
# Đề tài: Các yếu tố vĩ mô liên quan đến thất nghiệp tại LMICs (2015-2025)
# Mục tiêu: Tải, làm sạch, phân tích khuyết thiếu, lọc >= 8 năm liên tục và xuất file
# Quy ước: Sử dụng 100% dấu = cho các phép gán
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. CÀI ĐẶT VÀ NẠP CÁC THƯ VIỆN CẦN THIẾT
# ------------------------------------------------------------------------------
options(timeout = 300)
ds_goi = c("WDI", "dplyr", "readr")
for (goi in ds_goi) {
  if (!require(goi, character.only = TRUE)) {
    install.packages(goi)
    library(goi, character.only = TRUE)
  }
}

# ------------------------------------------------------------------------------
# 2. KHAI BÁO CHỈ BÁO & TẢI DỮ LIỆU WDI (2015 - 2025)
# ------------------------------------------------------------------------------
chi_bao = c(
  Unemployment   = "SL.UEM.TOTL.ZS",      # Tỷ lệ thất nghiệp (% LLLĐ - ILO)
  GDP_growth     = "NY.GDP.MKTP.KD.ZG",   # Tăng trưởng GDP thực (%/năm)
  GDP_pc         = "NY.GDP.PCAP.KD",      # GDP bình quân đầu người (USD cố định 2015)
  Inflation      = "FP.CPI.TOTL.ZG",      # Tỷ lệ lạm phát CPI (%/năm)
  FDI            = "BX.KLT.DINV.WD.GD.ZS",# FDI ròng dòng vào (% GDP)
  Trade          = "NE.TRD.GNFS.ZS",      # Độ mở thương mại (% GDP)
  Female_LFPR    = "SL.TLF.CACT.FE.ZS",   # Tỷ lệ tham gia LLLĐ của nữ (% nữ 15+)
  Credit_private = "FS.AST.PRVT.GD.ZS"    # Tín dụng tư nhân trong nước (% GDP)
)

data_raw = WDI(country = "all", indicator = chi_bao, start = 2015, end = 2025, extra = TRUE)

# ------------------------------------------------------------------------------
# 3. TIỀN XỬ LÝ PHẠM VI (LMICs) & TẠO BIẾN LOGARIT NGAY TỪ ĐẦU
# ------------------------------------------------------------------------------
nhom_lmic = c("Low income", "Lower middle income", "Upper middle income")

data_lmic = data_raw %>%
  filter(region != "Aggregates", income %in% nhom_lmic) %>%
  select(iso3c, country, year, income, region, all_of(names(chi_bao))) %>%
  mutate(
    year = as.numeric(as.character(year)),
    ln_GDP_pc = log(GDP_pc) # Biến kiểm soát theo đúng đề cương
  )

# Danh sách 8 biến nghiên cứu chính
bien_nghien_cuu = c("Unemployment", "GDP_growth", "ln_GDP_pc", "Inflation", 
                    "FDI", "Trade", "Female_LFPR", "Credit_private")

# ------------------------------------------------------------------------------
# 4. PHÂN TÍCH DỮ LIỆU KHUYẾT THIẾU (MISSING-VALUE COVERAGE TABLE)
# ------------------------------------------------------------------------------
coverage_table = data.frame(
  Bien_so          = bien_nghien_cuu,
  So_quan_sat_du   = sapply(data_lmic[bien_nghien_cuu], function(x) sum(!is.na(x))),
  So_quan_sat_thieu= sapply(data_lmic[bien_nghien_cuu], function(x) sum(is.na(x))),
  Ty_le_day_du     = round(sapply(data_lmic[bien_nghien_cuu], function(x) mean(!is.na(x)) * 100), 2)
)
cat("\n=== BẢNG PHÂN TÍCH ĐỘ BAO PHỦ DỮ LIỆU (COVERAGE TABLE) ===\n")
print(coverage_table)

# ------------------------------------------------------------------------------
# 5. LỌC ĐẦY ĐỦ (COMPLETE CASES) & LỌC CHUỖI >= 8 NĂM LIÊN TỤC (TÍCH HỢP DUY NHẤT 1 LẦN)
# ------------------------------------------------------------------------------
# Hàm xác định chuỗi năm liên tục dài nhất của từng nước
tinh_nam_lien_tuc = function(nam) {
  nam = sort(unique(nam))
  if (length(nam) == 0) return(0L)
  r = rle(diff(nam) == 1)
  if (!any(r$values)) return(1L)
  max(r$lengths[r$values]) + 1L
}

# Lọc dòng sạch dữ liệu và kiểm tra tính liên tục
panel_clean_final = data_lmic %>%
  filter(if_all(all_of(bien_nghien_cuu), ~ !is.na(.x))) %>%
  group_by(iso3c) %>%
  filter(tinh_nam_lien_tuc(year) >= 8) %>%
  ungroup() %>%
  arrange(iso3c, year) # Sắp xếp bảng dữ liệu chuẩn 1 lần duy nhất

# ------------------------------------------------------------------------------
# 6. KIỂM TRA CHẤT LƯỢNG MẪU TẬP TRUNG (SANITY CHECKS)
# ------------------------------------------------------------------------------
cat("\n======================================================\n")
cat("      KIỂM TRA CHẤT LƯỢNG BỘ DỮ LIỆU PANEL_CLEAN_FINAL \n")
cat("======================================================\n")
cat("Số quốc gia đạt chuẩn (>= 8 năm liên tục):", n_distinct(panel_clean_final$iso3c), "\n")
cat("Tổng số quan sát sạch:", nrow(panel_clean_final), "\n\n")

cat("Phân bổ số quốc gia theo nhóm thu nhập:\n")
print(panel_clean_final %>% distinct(iso3c, income) %>% count(income))

# Kiểm tra trùng lặp và ô NA
stopifnot(!anyDuplicated(panel_clean_final[, c("iso3c", "year")]))
stopifnot(sum(is.na(panel_clean_final[, bien_nghien_cuu])) == 0)

cat("\n6 dòng đầu tiên của dữ liệu bàn giao:\n")
print(head(panel_clean_final[, c("iso3c", "country", "year", "income", bien_nghien_cuu)]))

# ------------------------------------------------------------------------------
# 7. XUẤT FILE BÀN GIAO CHUẨN DẤU PHẨY (,) + EXCEL (.XLSX) CHO THÀNH VIÊN B VÀ C
# ------------------------------------------------------------------------------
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
}

xuat_excel_chuan = function(du_lieu, duong_dan_xlsx, ten_sheet = "Data") {
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    tryCatch(install.packages("openxlsx", quiet = TRUE), error = function(e) NULL)
  }
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    warning("Chưa có gói 'openxlsx'. Tạm bỏ qua xuất XLSX: ", duong_dan_xlsx)
    return(invisible(FALSE))
  }
  dir.create(dirname(duong_dan_xlsx), recursive = TRUE, showWarnings = FALSE)
  wb = openxlsx::createWorkbook()
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Segoe UI")
  sh = substr(gsub("[/:*?<>|]", "_", ten_sheet), 1, 31)
  df = as.data.frame(du_lieu, stringsAsFactors = FALSE)
  openxlsx::addWorksheet(wb, sh)
  openxlsx::writeData(wb, sheet = sh, x = df, startRow = 1, startCol = 1, borders = "none")
  st_hdr = openxlsx::createStyle(
    fontName = "Segoe UI", fontSize = 10.5, fontColour = "#FFFFFF",
    textDecoration = "bold", fgFill = "#1B365D", halign = "center",
    valign = "center", wrapText = TRUE, border = "TopBottomLeftRight", borderColour = "#2C4D75"
  )
  st_even = openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#FFFFFF", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  st_odd  = openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#F7FAFD", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  openxlsx::addStyle(wb, sh, st_hdr, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
  openxlsx::setRowHeights(wb, sh, rows = 1, heights = 26)
  if (nrow(df) > 0) {
    r_all = 2:(nrow(df) + 1)
    if (any(r_all %% 2 == 0)) openxlsx::addStyle(wb, sh, st_even, rows = r_all[r_all %% 2 == 0], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
    if (any(r_all %% 2 == 1)) openxlsx::addStyle(wb, sh, st_odd,  rows = r_all[r_all %% 2 == 1], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
    openxlsx::setRowHeights(wb, sh, rows = r_all, heights = 20)
    for (j in seq_len(ncol(df))) {
      if (is.numeric(df[[j]])) {
        fmt = if (tolower(names(df)[j]) == "year") "0" else if (all(is.na(df[[j]]) | df[[j]] == floor(df[[j]]))) "#,##0" else "0.000"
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

ghi_csv_chuan(panel_clean_final, "panel_clean_final.csv")
xuat_excel_chuan(panel_clean_final, "panel_clean_final.xlsx", "panel_clean_final")
save(panel_clean_final, file = "panel_clean_final.RData")
ghi_csv_chuan(coverage_table, "coverage_table.csv")
xuat_excel_chuan(coverage_table, "coverage_table.xlsx", "coverage_table")

cat("\n>>> ĐÃ HOÀN TẤT VÀ XUẤT FILE SẠCH (.CSV DẤU PHẨY, .XLSX, .RDATA) THÀNH CÔNG! <<<\n")