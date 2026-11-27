# ==============================================================================
# GIAI ĐOẠN 1: KHUNG CODE R DÀNH CHO THÀNH VIÊN B (NOBITA BÁC SĨ MÔ HÌNH)
# Kế thừa trực tiếp từ bảng: data_model_df (trong real data economic - input - NEW.R)
# ==============================================================================

# ------------------------------------------------------------------------------
# BƯỚC 1: KIỂM TRA VÀ NẠP CÁC GÓI KINH TẾ LƯỢNG
# ------------------------------------------------------------------------------
# plm      : Chuyên trị dữ liệu bảng (Pooled OLS, FEM, REM, F-test, Breusch-Pagan LM, Hausman)
# lmtest   : Chuyên thực hiện các kiểm định chẩn đoán khuyết tật (Breusch-Pagan, Wooldridge)
# sandwich : Tính sai số chuẩn vững gom cụm (Cluster-Robust Standard Errors)
# stargazer: Xuất bảng kết quả hồi quy đối chiếu chuyên nghiệp

packages = c("plm", "lmtest", "sandwich", "stargazer")
for (p in packages) {
  if (!require(p, character.only = TRUE)) {
    install.packages(p)
    library(p, character.only = TRUE)
  }
}


# ------------------------------------------------------------------------------
# BƯỚC 2: TIẾP NHẬN DỮ LIỆU & ĐỊNH NGHĨA CẤU TRÚC DỮ LIỆU BẢNG (pdata.frame)
# ------------------------------------------------------------------------------
# Bảng data_model_df đã được làm sạch đầy đủ 89 nước (cập nhật thực tế từ 88 nước ở BM02), có sẵn các biến trễ t-1
# Ta chuyển data_model_df thành đối tượng pdata.frame để R hiểu:
# - iso3c: Mã quốc gia (đơn vị cá thể i)
# - year : Năm quan sát (thời gian t)

# Nạp dữ liệu trễ 916 dòng từ ổ cứng (nếu chưa có trong bộ nhớ)
if (!exists("data_model_df")) {
  if (file.exists("data_model_df.RData")) {
    load("data_model_df.RData")
  } else {
    stop("Chưa tìm thấy file data_model_df.RData! Hãy chạy file tạo biến trễ trước.")
  }
}

# Chuyển đổi thành pdata.frame cho mô hình dữ liệu bảng
pdata = pdata.frame(data_model_df, index = c("iso3c", "year"))


# ------------------------------------------------------------------------------
# BƯỚC 3: THIẾT LẬP PHƯƠNG TRÌNH HỒI QUY CHUẨN CỦA ĐỀ TÀI
# ------------------------------------------------------------------------------
# Biến phụ thuộc: Unemployment (Tỷ lệ thất nghiệp tại năm t)
# Biến giải thích: Toàn bộ 7 biến vĩ mô lấy trễ 1 kỳ (t-1) để giảm thiểu tác động ngược
formula_model = Unemployment ~ lag_GDP_growth + lag_Inflation + lag_FDI + 
  lag_Trade + lag_Female_LFPR + lag_Credit_private + 
  lag_log_GDP_pc


# ------------------------------------------------------------------------------
# BƯỚC 4: ƯỚC LƯỢNG 3 MÔ HÌNH DỮ LIỆU BẢNG CƠ SỞ (POOLED OLS, FEM, REM)
# ------------------------------------------------------------------------------

# 1. Mô hình Pooled OLS (Hồi quy gộp - xem các quốc gia đều có đặc tính như nhau)
model_pooled = plm(formula_model, data = pdata, model = "pooling")

# 2. Mô hình FEM (Tác động cố định - khử bỏ đặc tính riêng bất biến theo thời gian của từng nước)
model_fem = plm(formula_model, data = pdata, model = "within", effect = "individual")

# 3. Mô hình REM (Tác động ngẫu nhiên - giả định đặc thù riêng của nước không dính dáng tới biến vĩ mô)
model_rem = plm(formula_model, data = pdata, model = "random")


# ------------------------------------------------------------------------------
# BƯỚC 5: BỘ 3 KIỂM ĐỊNH LỰA CHỌN MÔ HÌNH TỐI ƯU
# ------------------------------------------------------------------------------

cat("\n======================================================\n")
cat("          BỘ 3 KIỂM ĐỊNH LỰA CHỌN MÔ HÌNH TỐI ƯU       \n")
cat("======================================================\n")

# --- Kiểm định 1: F-test (Chow Test) so sánh Pooled OLS vs FEM ---
# H0: Không có hiệu ứng riêng của từng quốc gia (Chọn Pooled OLS)
# H1: Tồn tại hiệu ứng riêng của từng quốc gia (Chọn FEM)
ftest_res = pFtest(model_fem, model_pooled)
cat("\n1. KẾT QUẢ F-TEST (Pooled OLS vs FEM):\n")
print(ftest_res)
cat("-> Hướng dẫn đọc: Nếu p-value < 0.05, bác bỏ H0 => Mô hình FEM tốt hơn Pooled OLS.\n")

# --- Kiểm định 2: Breusch-Pagan LM Test so sánh Pooled OLS vs REM ---
# H0: Không có hiệu ứng ngẫu nhiên giữa các nước (Chọn Pooled OLS)
# H1: Có hiệu ứng ngẫu nhiên giữa các nước (Chọn REM)
lmtest_res = plmtest(model_pooled, type = "bp")
cat("\n2. KẾT QUẢ BREUSCH-PAGAN LM TEST (Pooled OLS vs REM):\n")
print(lmtest_res)
cat("-> Hướng dẫn đọc: Nếu p-value < 0.05, bác bỏ H0 => Mô hình REM tốt hơn Pooled OLS.\n")

# --- Kiểm định 3: Hausman Test so sánh FEM vs REM (Phán quyết quan trọng nhất) ---
# H0: Đặc thù quốc gia không tương quan với các biến giải thích (REM hiệu quả hơn)
# H1: Đặc thù quốc gia có tương quan với các biến giải thích (REM bị chệch, PHẢI CHỌN FEM)
hausman_res = phtest(model_fem, model_rem)
cat("\n3. KẾT QUẢ HAUSMAN TEST (FEM vs REM):\n")
print(hausman_res)
cat("-> Hướng dẫn đọc: Nếu p-value < 0.05, bác bỏ H0 => CHỌN MÔ HÌNH FEM LÀ MÔ HÌNH TỐI ƯU!\n")


# ------------------------------------------------------------------------------
# BƯỚC 6: BẮT BỆNH KHUYẾT TẬT THỐNG KÊ TRÊN MÔ HÌNH ĐƯỢC CHỌN (FEM)
# ------------------------------------------------------------------------------

cat("\n======================================================\n")
cat("          BẮT BỆNH KHUYẾT TẬT TRÊN MÔ HÌNH FEM         \n")
cat("======================================================\n")

# --- Bệnh 1: Kiểm tra Phương sai sai số thay đổi (Breusch-Pagan Test) ---
# H0: Phương sai sai số đồng nhất (Homoskedasticity - Khỏe mạnh)
# H1: Phương sai sai số thay đổi (Heteroskedasticity - Bị khuyết tật)
bp_res = bptest(formula_model, data = pdata, studentize = TRUE)
cat("\n1. KIỂM ĐỊNH PHƯƠNG SAI THAY ĐỔI (Breusch-Pagan Test):\n")
print(bp_res)
cat("-> Hướng dẫn đọc: Nếu p-value < 0.05, mô hình bị bệnh Phương sai sai số thay đổi.\n")

# --- Bệnh 2: Kiểm tra Tự tương quan chuỗi bậc 1 (Wooldridge Test cho Panel) ---
# H0: Không có tự tương quan bậc 1 trong sai số (Khỏe mạnh)
# H1: Có tự tương quan bậc 1 qua các năm (Bị khuyết tật)
wool_res = pbgtest(model_fem)
cat("\n2. KIỂM ĐỊNH TỰ TƯƠNG QUAN BẬC 1 (Wooldridge / Breusch-Godfrey Test):\n")
print(wool_res)
cat("-> Hướng dẫn đọc: Nếu p-value < 0.05, mô hình bị bệnh Tự tương quan giữa các năm.\n")


# ------------------------------------------------------------------------------
# BƯỚC 7: KÊ ĐƠN THUỐC ĐẶC TRỊ BẰNG CLUSTER-ROBUST STANDARD ERRORS
# ------------------------------------------------------------------------------
# Khi mô hình dính cả Phương sai thay đổi và Tự tương quan, các giá trị p-value thường
# sẽ bị phóng đại giả tạo (sai lệch suy diễn thống kê).
# "Thuốc đặc trị": Tính ma trận hiệp phương sai vững gom cụm theo từng quốc gia (iso3c).

# 1. Định nghĩa hàm tính sai số chuẩn vững cụm (dùng chung cho cả FEM và TWFE của Dũng)
tinh_cluster_se = function(mo_hinh) {
  vcovHC(mo_hinh, method = "arellano", type = "HC1", cluster = "group")
}

# 2. Tính sai số chuẩn cụm cho FEM
cov_cluster_fem = tinh_cluster_se(model_fem)
fem_robust = coeftest(model_fem, vcov = cov_cluster_fem)

cat("\n======================================================\n")
cat("   KẾT QUẢ FEM SAU KHI CHỮA BỆNH (CLUSTER-ROBUST SE)  \n")
cat("======================================================\n")
print(fem_robust)

# 3. Xuất bảng so sánh đối chiếu giữa FEM gốc và FEM sau khi sửa sai số chuẩn
stargazer(
  model_fem, model_fem,
  se = list(NULL, sqrt(diag(cov_cluster_fem))),
  type = "text",
  title = "Bảng so sánh: FEM thường vs FEM Cluster-Robust SE",
  column.labels = c("FEM (Standard SE)", "FEM (Cluster-Robust SE)"),
  dep.var.labels = "Tỷ lệ thất nghiệp (Unemployment)"
)

cat("\n>>> ĐÃ HOÀN TẤT TOÀN BỘ KHUNG CODE CHO THÀNH VIÊN B <<<\n")

# Hàm xuất CSV chuẩn dấu phẩy UTF-8 BOM và Excel (.xlsx) chuyên nghiệp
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

# Lưu bảng dữ liệu trễ chuẩn 916 dòng và mô hình bàn giao cho Hoàng Dũng
save(data_model_df, file = "data_model_df.RData")
ghi_csv_chuan(data_model_df, "data_model_df.csv")
xuat_excel_chuan(data_model_df, "data_model_df.xlsx", "data_model_df")
save(model_fem, cov_cluster_fem, tinh_cluster_se, formula_model, file = "B_ban_giao_mo_hinh_baseline.RData")

cat("\n>>> ĐÃ LƯU data_model_df (.RData, .csv dấu phẩy, .xlsx) VÀ FILE BÀN GIAO THÀNH CÔNG! <<<\n")