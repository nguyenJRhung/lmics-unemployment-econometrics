# ==============================================================================
# GIAI ĐOẠN 2 - THÀNH VIÊN B (PHI HÙNG): HỒI QUY CƠ SỞ & CHẨN ĐOÁN MÔ HÌNH
# File: 02_Hung_MoHinh_Baseline.R
# Đề tài: Các yếu tố kinh tế vĩ mô liên quan đến thất nghiệp tại LMICs (2015–2025)
# Quy ước code: Sử dụng dấu = cho phép gán, đồng bộ với pipeline của nhóm.
# ==============================================================================
#
# TỔNG QUAN LUỒNG XỬ LÝ (PIPELINE) CỦA THÀNH VIÊN B:
#   [Đầu vào 1] data_model_df.RData (916 quan sát, 89 quốc gia LMICs, 7 biến trễ t-1)
#   [Đầu vào 2] output_heatmap/ (Cảnh báo sớm đa cộng tuyến do Kim Chi bàn giao trước 16/11)
#       │
#       ├──> BƯỚC 1–3 : Nạp gói, định nghĩa dữ liệu bảng pdata.frame & phương trình
#       ├──> BƯỚC 3B  : Tiếp nhận output_heatmap của Kim Chi & kiểm chứng VIF trên 7 biến trễ (N = 916)
#       │               -> Xác nhận không có đa cộng tuyến nghiêm trọng -> CHỐT giữ đủ 7 biến
#       ├──> BƯỚC 4   : Ước lượng 3 mô hình tĩnh: Pooled OLS, FEM (1 chiều), REM
#       ├──> BƯỚC 5   : Bộ 3 kiểm định chọn mô hình (F-test, BP-LM, Hausman) -> Chọn FEM
#       ├──> BƯỚC 6   : Bộ 2 kiểm định bắt bệnh trên FEM (Phương sai thay đổi & Tự tương quan)
#       ├──> BƯỚC 7   : Kê đơn thuốc Cluster-Robust SE (hàm tinh_cluster_se)
#       ├──> BƯỚC 8   : Xuất Bảng 4.2 hồi quy 4 cột (Pooled OLS | REM | FEM | FEM Cluster-SE)
#       ├──> BƯỚC 9   : Xuất Bảng tóm tắt 5 kiểm định tự động (.csv)
#       ├──> BƯỚC 10  : Vẽ 3 biểu đồ trực quan (.png, 300 dpi) phục vụ thuyết trình & báo cáo
#       └──> BƯỚC 11  : Đóng gói bàn giao B_ban_giao_mo_hinh_baseline.RData cho Hoàng Dũng
# ==============================================================================


# ------------------------------------------------------------------------------
# BƯỚC 0: TỰ ĐỘNG NHẬN DIỆN THƯ MỤC DỰ ÁN & THIẾT LẬP ĐƯỜNG DẪN ĐẦU RA
# ------------------------------------------------------------------------------
# Giúp script chạy mượt mà dù bạn mở RStudio từ thư mục GĐ2/, Data/ hay 02_Scripts/
tim_thu_muc_du_an = function() {
  ung_vien = c(".", "..")
  if (requireNamespace("rstudioapi", quietly = TRUE)) {
    ctx_path = tryCatch(rstudioapi::getSourceEditorContext()$path, error = function(e) "")
    if (nzchar(ctx_path)) {
      script_dir = dirname(ctx_path)
      ung_vien = unique(c(script_dir, dirname(script_dir), ung_vien))
    }
  }
  for (goc in ung_vien) {
    for (data_sub in c("Data", "01_Data", ".")) {
      duong_dan_thu = file.path(goc, data_sub, "data_model_df.RData")
      if (file.exists(duong_dan_thu)) {
        root_chuan = normalizePath(goc, winslash = "/", mustWork = FALSE)
        if (basename(root_chuan) %in% c("Data", "01_Data", "02_Scripts")) {
          root_chuan = dirname(root_chuan)
        }
        return(list(
          root = root_chuan,
          data_file = normalizePath(duong_dan_thu, winslash = "/", mustWork = TRUE)
        ))
      }
    }
  }
  stop(paste(
    "Không tìm thấy file 'data_model_df.RData'!",
    "Vui lòng đặt thư mục làm việc (Working Directory) tại thư mục gốc GĐ2 hoặc Data/."
  ))
}

duong_dan = tim_thu_muc_du_an()
thu_muc_goc = duong_dan$root
file_du_lieu = duong_dan$data_file

# Tạo sẵn cấu trúc thư mục đầu ra chuẩn theo file Cấu trúc thư lưu trữ Data.txt
dir_tables  = file.path(thu_muc_goc, "03_Outputs", "Tables")
dir_figures = file.path(thu_muc_goc, "03_Outputs", "Figures")
dir_handoff = file.path(thu_muc_goc, "03_Outputs", "Handoff_RData")

dir.create(dir_tables,  recursive = TRUE, showWarnings = FALSE)
dir.create(dir_figures, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_handoff, recursive = TRUE, showWarnings = FALSE)

cat("\n==============================================================================\n")
cat("   CHƯƠNG TRÌNH CHẠY MÔ HÌNH BASELINE & CHẨN ĐOÁN (THÀNH VIÊN B - PHI HÙNG)   \n")
cat("==============================================================================\n")
cat("[Thư mục gốc]  :", thu_muc_goc, "\n")
cat("[File dữ liệu] :", file_du_lieu, "\n")
cat("[Thư mục xuất] :", file.path(thu_muc_goc, "03_Outputs"), "\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 1: KIỂM TRA VÀ NẠP CÁC THƯ VIỆN KINH TẾ LƯỢNG & TRỰC QUAN HÓA
# ------------------------------------------------------------------------------
# Nhóm gói kinh tế lượng cốt lõi (kế thừa từ GĐ1):
#   - plm      : Hồi quy dữ liệu bảng (Pooled OLS, FEM, REM) & F-test, LM-test, Hausman
#   - lmtest   : Kiểm định khuyết tật (Breusch-Pagan) & coeftest() gắn sai số chuẩn mới
#   - sandwich : Tính ma trận hiệp phương sai vững gom cụm (vcovHC Cluster-Robust SE)
#   - stargazer: Xuất bảng hồi quy nhiều cột chuẩn học thuật (.txt & .html)
# Nhóm gói hỗ trợ xử lý, xuất CSV chuẩn UTF-8 & vẽ biểu đồ 300 dpi:
#   - dplyr, readr, ggplot2, cowplot, scales

ds_goi = c("plm", "lmtest", "sandwich", "stargazer",
           "dplyr", "readr", "ggplot2", "cowplot", "scales")

for (p in ds_goi) {
  if (!require(p, character.only = TRUE, quietly = TRUE)) {
    install.packages(p)
    library(p, character.only = TRUE)
  }
}


# ------------------------------------------------------------------------------
# BƯỚC 2: TIẾP NHẬN DỮ LIỆU & ĐỊNH NGHĨA CẤU TRÚC DỮ LIỆU BẢNG (pdata.frame)
# ------------------------------------------------------------------------------
# Vì sao phải dùng pdata.frame(data_model_df, index = c("iso3c", "year"))?
#   -> R mặc định coi bảng dữ liệu là các dòng độc lập (cross-sectional).
#   -> pdata.frame() gắn "nhãn tọa độ" (i = iso3c, t = year) để plm() biết:
#      (1) Dòng nào thuộc cùng một quốc gia qua các năm (để khử alpha_i trong FEM)
#      (2) Thứ tự năm liền kề t-1, t của từng nước (để kiểm định tự tương quan & gom cụm)

load(file_du_lieu)
stopifnot(exists("data_model_df"))

pdata = pdata.frame(data_model_df, index = c("iso3c", "year"))
thong_tin_panel = pdim(pdata)

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 2: KIỂM TRA CẤU TRÚC DỮ LIỆU BẢNG (PANEL SANITY CHECK)\n")
cat("------------------------------------------------------------------------------\n")
cat(sprintf("• Số quan sát (N)         : %d dòng\n", thong_tin_panel$nT$N))
cat(sprintf("• Số quốc gia (n)         : %d quốc gia LMICs\n", thong_tin_panel$nT$n))
cat(sprintf("• Số năm quan sát (T)     : %d - %d năm/quốc gia (%s–%s)\n",
            min(thong_tin_panel$Tint$Ti), max(thong_tin_panel$Tint$Ti),
            min(data_model_df$year), max(data_model_df$year)))
cat(sprintf("• Cân bằng bảng           : %s\n",
            ifelse(thong_tin_panel$balanced, "Balanced (Cân bằng)", "Unbalanced (Không cân bằng)")))
cat("• Lưu ý khớp nối với A    : Tập EDA của Kim Chi có 921 dòng (năm t), sang tập mô hình\n")
cat("                            còn 916 dòng do 5 dòng khuyết năm đệm t-1 (AGO 2015, KAZ 2015, NAM 2015, AZE 2016, MWI 2017).\n")
cat("• Phân bổ theo nhóm thu nhập:\n")
phan_bo_thu_nhap = data_model_df %>%
  distinct(iso3c, income) %>%
  count(income, name = "So_quoc_gia")
print(as.data.frame(phan_bo_thu_nhap), row.names = FALSE)
cat("\n")


# ------------------------------------------------------------------------------
# BƯỚC 3: THIẾT LẬP PHƯƠNG TRÌNH HỒI QUY CHUẨN CỦA ĐỀ TÀI
# ------------------------------------------------------------------------------
# Biến phụ thuộc (Y_it)  : Unemployment (Tỷ lệ thất nghiệp tại năm t, % LLLĐ)
# 7 biến giải thích (t-1): Lấy trễ 1 kỳ nhằm hạn chế tác động ngược đồng thời
#                          (simultaneity/endogeneity) và phản ánh độ trễ chính sách.
# Lưu ý: Tên 7 biến trễ giữ đồng nhất 100% với Hoàng Dũng để khớp nối GĐ2/GĐ3.

formula_model = Unemployment ~ lag_GDP_growth + lag_Inflation + lag_FDI +
  lag_Trade + lag_Female_LFPR + lag_Credit_private +
  lag_log_GDP_pc

# Bảng tra cứu tên đẹp bằng tiếng Việt cho bảng biểu & biểu đồ
nhan_bien_dep = c(
  "lag_GDP_growth"     = "Tăng trưởng GDP (t-1)",
  "lag_Inflation"      = "Lạm phát CPI (t-1)",
  "lag_FDI"            = "Dòng vốn FDI ròng (t-1)",
  "lag_Trade"          = "Độ mở thương mại (t-1)",
  "lag_Female_LFPR"    = "Tham gia LLLĐ nữ (t-1)",
  "lag_Credit_private" = "Tín dụng tư nhân (t-1)",
  "lag_log_GDP_pc"     = "Log GDP bình quân đầu người (t-1)"
)

nhan_bien_stargazer = unname(nhan_bien_dep)


# ------------------------------------------------------------------------------
# BƯỚC 3B: TIẾP NHẬN CẢNH BÁO TỪ KIM CHI (output_heatmap/) & CHỐT BỘ BIẾN HỒI QUY
# ------------------------------------------------------------------------------
# Theo Sơ đồ làm việc nhóm & MotaGĐ2_1: Sau khi Kim Chi gửi thư mục output_heatmap/,
# Phi Hùng phải đọc cảnh báo tương quan/VIF từ tập 921 dòng của Chi, đồng thời
# tự kiểm chứng lại VIF & tương quan Within trực tiếp trên 7 biến trễ (N = 916)
# trước khi chạy mô hình ở Bước 4 nhằm chốt giữ đủ cả 7 biến hay cần loại bớt biến.

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 3B: KIỂM CHỨNG CẢNH BÁO ĐA CỘNG TUYẾN TỪ KIM CHI (output_heatmap)\n")
cat("------------------------------------------------------------------------------\n")

doc_csv_linh_hoat = function(path_csv) {
  readLines_first = readLines(path_csv, n = 1, warn = FALSE, encoding = "UTF-8")
  if (length(readLines_first) > 0 && grepl(";", readLines_first)) {
    read.csv2(path_csv, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  } else {
    read.csv(path_csv, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  }
}

# Xuất Excel gốc (.xlsx) định dạng chuyên nghiệp (không bao giờ lỗi dấu ;)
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
      col_nm = tolower(names(df)[j])
      if (is.numeric(df[[j]])) {
        fmt = if (all(is.na(df[[j]]) | df[[j]] == floor(df[[j]]))) "#,##0"
              else if (grepl("estimate|se_|gia_tri", col_nm)) "0.0000"
              else if (grepl("p_val|p_standard|p_cluster", col_nm)) "0.0000"
              else "0.000"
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

ung_vien_heatmap = c(
  file.path(thu_muc_goc, "03_Outputs", "output_heatmap"),
  file.path(thu_muc_goc, "output_heatmap"),
  file.path(thu_muc_goc, "Data", "output_heatmap")
)
dir_heatmap = ung_vien_heatmap[dir.exists(ung_vien_heatmap)][1]

bang_vif_chi_ref = NULL
if (!is.na(dir_heatmap)) {
  cat("• Đã tiếp nhận thư mục cảnh báo từ Kim Chi:", dir_heatmap, "\n")
  file_cb = file.path(dir_heatmap, "Canh_bao_som_cho_Hung.txt")
  if (file.exists(file_cb)) {
    nd_cb = readLines(file_cb, warn = FALSE, encoding = "UTF-8")
    cat("  [Tóm tắt file Canh_bao_som_cho_Hung.txt]\n")
    for (dong in nd_cb[nzchar(trimws(nd_cb))]) cat("   ", dong, "\n")
  }

  f_vif_p = file.path(dir_heatmap, "Bang_VIF.csv")
  f_vif_w = file.path(dir_heatmap, "Bang_VIF_within.csv")
  if (file.exists(f_vif_p) && file.exists(f_vif_w)) {
    df_vp = doc_csv_linh_hoat(f_vif_p)
    df_vw = doc_csv_linh_hoat(f_vif_w)
    bang_vif_chi_ref = merge(
      df_vp[, c("Bien", "VIF", "Tolerance")],
      df_vw[, c("Bien", "VIF_within")],
      by = "Bien", all.x = TRUE
    )
    names(bang_vif_chi_ref) = c("Bien_goc_Chi", "VIF_Pooled_Chi_921",
                                "Tolerance_Chi_921", "VIF_Within_Chi_921")
  }
} else {
  cat("! Lưu ý: Không thấy thư mục output_heatmap/ bên ngoài; tiến hành tự kiểm VIF độc lập.\n")
}

# Ánh xạ tên biến trễ (t-1) sang tên biến gốc của Kim Chi để đối chiếu 1-1
anh_xa_bien_chi = c(
  "lag_log_GDP_pc"     = "ln_GDP_pc",
  "lag_Credit_private" = "Credit",
  "lag_Trade"          = "Trade",
  "lag_FDI"            = "FDI",
  "lag_Female_LFPR"    = "FLFP",
  "lag_Inflation"      = "Inflation",
  "lag_GDP_growth"     = "GDP_growth"
)

bien_tre = names(anh_xa_bien_chi)
X_lag = as.data.frame(data_model_df[, bien_tre])

# 1. Kiểm tra trên dữ liệu gộp (Pooled lag, N = 916)
R_lag = cor(X_lag)
ev_lag = eigen(R_lag, symmetric = TRUE)$values
ci_lag = sqrt(max(ev_lag) / min(ev_lag))
vif_lag_pooled = diag(solve(R_lag))

ij_lag = which(upper.tri(R_lag), arr.ind = TRUE)
cap_lag = data.frame(
  Bien_1 = rownames(R_lag)[ij_lag[, 1]],
  Bien_2 = colnames(R_lag)[ij_lag[, 2]],
  r      = R_lag[ij_lag],
  stringsAsFactors = FALSE
)
cap_lag = cap_lag[order(-abs(cap_lag$r)), ]

# 2. Kiểm tra trực tiếp trên không gian Within-FEM (khử trung bình từng quốc gia iso3c, N = 916)
X_lag_within = X_lag
for (v in bien_tre) {
  X_lag_within[[v]] = data_model_df[[v]] - ave(data_model_df[[v]], data_model_df$iso3c, FUN = mean)
}
R_lag_within = cor(X_lag_within)
ev_lag_within = eigen(R_lag_within, symmetric = TRUE)$values
ci_lag_within = sqrt(max(ev_lag_within) / min(ev_lag_within))
vif_lag_within = diag(solve(R_lag_within))

ij_w = which(upper.tri(R_lag_within), arr.ind = TRUE)
cap_lag_within = data.frame(
  Bien_1 = rownames(R_lag_within)[ij_w[, 1]],
  Bien_2 = colnames(R_lag_within)[ij_w[, 2]],
  r      = R_lag_within[ij_w],
  stringsAsFactors = FALSE
)
cap_lag_within = cap_lag_within[order(-abs(cap_lag_within$r)), ]

bang_vif_hung = data.frame(
  Bien_tre            = bien_tre,
  Ten_tieng_Viet      = unname(nhan_bien_dep[bien_tre]),
  Bien_goc_Chi        = unname(anh_xa_bien_chi[bien_tre]),
  VIF_Pooled_Hung_916 = round(as.numeric(vif_lag_pooled[bien_tre]), 3),
  Tol_Pooled_Hung_916 = round(1 / as.numeric(vif_lag_pooled[bien_tre]), 3),
  VIF_Within_FEM_916  = round(as.numeric(vif_lag_within[bien_tre]), 3),
  Tol_Within_FEM_916  = round(1 / as.numeric(vif_lag_within[bien_tre]), 3),
  stringsAsFactors    = FALSE
)

if (!is.null(bang_vif_chi_ref)) {
  bang_vif_hung = bang_vif_hung %>%
    left_join(bang_vif_chi_ref, by = "Bien_goc_Chi")
}

bang_vif_hung$Danh_gia = ifelse(
  pmax(bang_vif_hung$VIF_Pooled_Hung_916, bang_vif_hung$VIF_Within_FEM_916) < 5,
  "An toàn (< 5) -> Giữ nguyên biến",
  "Cần kiểm tra (>= 5)"
)
bang_vif_hung = bang_vif_hung %>% arrange(desc(VIF_Pooled_Hung_916))

cat("\n• Kết quả tự kiểm tra trên tập hồi quy trễ của Hùng (data_model_df, N = 916):\n")
cat(sprintf("  - Cặp |r| lớn nhất (Pooled lag) : %s - %s (r = %.4f < 0.8)\n",
            cap_lag$Bien_1[1], cap_lag$Bien_2[1], cap_lag$r[1]))
cat(sprintf("  - Cặp |r| lớn nhất (Within FEM) : %s - %s (r_within = %.4f < 0.8)\n",
            cap_lag_within$Bien_1[1], cap_lag_within$Bien_2[1], cap_lag_within$r[1]))
cat(sprintf("  - Tương quan cặp lag_log_GDP_pc - lag_Credit_private trong Within FEM giảm chỉ còn: r = %.4f\n",
            R_lag_within["lag_log_GDP_pc", "lag_Credit_private"]))
cat(sprintf("  - Condition Index (Pooled lag)  : %.3f (< 30) | (Within FEM): %.3f (< 30)\n\n",
            ci_lag, ci_lag_within))

print(bang_vif_hung, row.names = FALSE)

# Cổng quyết định trước khi chạy Bước 4
stopifnot(all(abs(cap_lag$r) < 0.8),
          all(bang_vif_hung$VIF_Pooled_Hung_916 < 5),
          all(bang_vif_hung$VIF_Within_FEM_916 < 5))

file_vif_hung = file.path(dir_tables, "Bang_Kiem_tra_Da_cong_tuyen_VIF_Bien_tre.csv")
# Xuất CSV chuẩn Excel (dùng dấu , ngăn cách cột, dấu . thập phân, có UTF-8 BOM hiển thị chuẩn tiếng Việt)
write_excel_csv(bang_vif_hung, file_vif_hung, quote = "needed")
xuat_excel_chuan(bang_vif_hung, file.path(dir_tables, "Bang_Kiem_tra_Da_cong_tuyen_VIF_Bien_tre.xlsx"), "VIF_Bien_tre")
cat("\n=> PHÁN QUYẾT CHỐT MÔ HÌNH: Cả Pooled VIF (max = ", max(bang_vif_hung$VIF_Pooled_Hung_916),
    ") lẫn Within-FEM VIF (max = ", max(bang_vif_hung$VIF_Within_FEM_916),
    ") đều rất thấp (< 5).\n", sep = "")
cat("   Chấp thuận giữ nguyên đủ 7 biến trễ trong formula_model và tiến hành Bước 4–11!\n")
cat("[OK] Đã lưu bảng đối chiếu VIF:", file_vif_hung, "\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 4: ƯỚC LƯỢNG 3 MÔ HÌNH DỮ LIỆU BẢNG CƠ SỞ (POOLED OLS, FEM, REM)
# ------------------------------------------------------------------------------
# So sánh cách 3 mô hình xử lý đặc thù riêng bất biến theo thời gian (alpha_i) của từng nước
# (ví dụ: thể chế, vị trí địa lý, cấu trúc dân số, văn hóa lao động...):
#   1. Pooled OLS : Coi mọi quốc gia giống hệt nhau (alpha_i = alpha chung). Dễ bị chệch
#                   nếu đặc thù quốc gia tương quan với các biến vĩ mô (Omitted Variable Bias).
#   2. FEM        : Cho phép mỗi nước có hằng số riêng alpha_i và KHỬ SẠCH alpha_i bằng phép
#                   biến đổi within (trừ đi trung bình của chính quốc gia đó). Không bị chệch
#                   kể cả khi alpha_i tương quan với biến giải thích X.
#   3. REM        : Coi alpha_i là biến ngẫu nhiên nằm trong sai số. Giả định cực mạnh rằng
#                   Cov(alpha_i, X_{i,t-1}) = 0. Nếu giả định này sai -> REM bị chệch!

model_pooled = plm(formula_model, data = pdata, model = "pooling")
model_fem    = plm(formula_model, data = pdata, model = "within", effect = "individual")
model_rem    = plm(formula_model, data = pdata, model = "random")


# ------------------------------------------------------------------------------
# BƯỚC 5: BỘ 3 KIỂM ĐỊNH LỰA CHỌN MÔ HÌNH TỐI ƯU
# ------------------------------------------------------------------------------
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 5: BỘ 3 KIỂM ĐỊNH LỰA CHỌN MÔ HÌNH TỐI ƯU (OLS vs REM vs FEM)\n")
cat("------------------------------------------------------------------------------\n")

# 1. F-test (Chow Test): Pooled OLS vs FEM
#    H0: Mọi quốc gia có chung hệ số chặn (Chọn Pooled OLS)
#    H1: Tồn tại khác biệt cố định giữa các quốc gia (Chọn FEM)
ftest_res = pFtest(model_fem, model_pooled)

# 2. Breusch-Pagan LM Test: Pooled OLS vs REM
#    H0: Phương sai hiệu ứng ngẫu nhiên bằng 0 (Chọn Pooled OLS)
#    H1: Tồn tại hiệu ứng ngẫu nhiên giữa các nước (Chọn REM)
lmtest_res = plmtest(model_pooled, type = "bp")

# 3. Hausman Test: REM vs FEM (Phán quyết quan trọng nhất)
#    H0: Cov(alpha_i, X) = 0 -> REM vững & hiệu quả hơn (Chọn REM)
#    H1: Cov(alpha_i, X) != 0 -> REM bị chệch, BẮT BUỘC CHỌN FEM
hausman_res = phtest(model_fem, model_rem)

cat(sprintf("1. F-test (Pooled OLS vs FEM)   : F = %.2f (df1=%d, df2=%d), p-value = %s -> %s\n",
            as.numeric(ftest_res$statistic), ftest_res$parameter[1], ftest_res$parameter[2],
            format.pval(ftest_res$p.value, eps = 2.2e-16),
            ifelse(ftest_res$p.value < 0.05, "Bác bỏ H0 -> Chọn FEM", "Chưa bác bỏ H0 -> Pooled OLS")))

cat(sprintf("2. BP LM-test (Pooled vs REM)   : Chi-sq = %.2f (df=%d), p-value = %s -> %s\n",
            as.numeric(lmtest_res$statistic), lmtest_res$parameter[1],
            format.pval(lmtest_res$p.value, eps = 2.2e-16),
            ifelse(lmtest_res$p.value < 0.05, "Bác bỏ H0 -> Chọn REM", "Chưa bác bỏ H0 -> Pooled OLS")))

cat(sprintf("3. Hausman Test (FEM vs REM)    : Chi-sq = %.2f (df=%d), p-value = %s -> %s\n\n",
            as.numeric(hausman_res$statistic), hausman_res$parameter[1],
            format.pval(hausman_res$p.value, eps = 2.2e-16),
            ifelse(hausman_res$p.value < 0.05, "Bác bỏ H0 -> CHỐT CHỌN FEM!", "Chưa bác bỏ H0 -> Chọn REM")))


# ------------------------------------------------------------------------------
# BƯỚC 6: BỘ 2 KIỂM ĐỊNH BẮT BỆNH KHUYẾT TẬT THỐNG KÊ TRÊN MÔ HÌNH FEM
# ------------------------------------------------------------------------------
cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 6: BẮT BỆNH KHUYẾT TẬT THỐNG KÊ TRÊN MÔ HÌNH FEM\n")
cat("------------------------------------------------------------------------------\n")

# Bệnh 1: Phương sai sai số thay đổi (Heteroskedasticity) - Breusch-Pagan Test
#   H0: Phương sai sai số đồng nhất giữa các nước/quan sát
#   H1: Phương sai sai số thay đổi (phổ biến do quy mô kinh tế các nước rất khác nhau)
bp_res = bptest(formula_model, data = pdata, studentize = TRUE)

# Bệnh 2: Tự tương quan chuỗi bậc 1 (Serial Correlation) - Wooldridge / Breusch-Godfrey
#   H0: Không có tự tương quan bậc 1 trong phần dư qua các năm
#   H1: Sai số năm nay tương quan với năm trước (thất nghiệp có tính "ì" / quán tính cao)
wool_res = pbgtest(model_fem)

cat(sprintf("4. Breusch-Pagan (Phương sai thay đổi): BP = %.3f (df=%d), p-value = %s -> %s\n",
            as.numeric(bp_res$statistic), bp_res$parameter[1],
            format.pval(bp_res$p.value, eps = 2.2e-16),
            ifelse(bp_res$p.value < 0.05, "BỊ BỆNH Phương sai thay đổi!", "Không vi phạm")))

cat(sprintf("5. BG/Wooldridge (Tự tương quan)      : Chi-sq = %.2f (df=%d), p-value = %s -> %s\n",
            as.numeric(wool_res$statistic), wool_res$parameter[1],
            format.pval(wool_res$p.value, eps = 2.2e-16),
            ifelse(wool_res$p.value < 0.05, "BỊ BỆNH Tự tương quan chuỗi!", "Không vi phạm")))

cat("=> HỆ QUẢ NẾU KHÔNG CHỮA: Hệ số ước lượng (Estimate) KHÔNG bị chệch, nhưng Sai số chuẩn\n")
cat("   (Standard Error) thường bị đánh giá thấp giả tạo -> t-stat phóng đại -> kết luận sai (Dương tính giả)!\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 7: KÊ ĐƠN THUỐC ĐẶC TRỊ BẰNG CLUSTER-ROBUST STANDARD ERRORS
# ------------------------------------------------------------------------------
# Định nghĩa hàm tái sử dụng (đóng gói bàn giao cho Hoàng Dũng):
# - method = "arellano": Ước lượng vcov vững theo chuẩn Arellano (1987), chịu được ĐỒNG THỜI
#                        cả phương sai thay đổi lẫn tự tương quan bất kỳ trong nội bộ cụm.
# - type = "HC1"       : Hiệu chỉnh bậc tự do mẫu hữu hạn (tương đương chuẩn Stata `vce(cluster)`).
# - cluster = "group"  : Gom cụm theo đơn vị cá thể (mã quốc gia `iso3c`), cho phép sai số
#                        trong cùng một nước qua 2015–2025 tương quan tự do với nhau.

tinh_cluster_se = function(mo_hinh) {
  vcovHC(mo_hinh, method = "arellano", type = "HC1", cluster = "group")
}

# Áp dụng cho FEM (Cột 4) và Pooled OLS (Cột 1 theo yêu cầu GĐ2)
cov_cluster_fem    = tinh_cluster_se(model_fem)
fem_robust         = coeftest(model_fem, vcov = cov_cluster_fem)

cov_cluster_pooled = tinh_cluster_se(model_pooled)
pooled_robust      = coeftest(model_pooled, vcov = cov_cluster_pooled)

# Hàm gán dấu sao theo chuẩn Kinh tế lượng / Stargazer (* p<0.1, ** p<0.05, *** p<0.01)
gan_sao_ktl = function(p_val) {
  ifelse(p_val < 0.01, "***",
         ifelse(p_val < 0.05, "**",
                ifelse(p_val < 0.10, "*", "Không")))
}

# Trích xuất bảng so sánh chi tiết trước & sau khi chữa bệnh trên FEM
fem_std_ct = coeftest(model_fem)
bang_so_sanh_fem = data.frame(
  Bien_so          = rownames(fem_std_ct),
  Ten_tieng_Viet   = unname(nhan_bien_dep[rownames(fem_std_ct)]),
  Estimate         = round(fem_std_ct[, "Estimate"], 4),
  SE_Standard      = round(fem_std_ct[, "Std. Error"], 4),
  SE_Cluster       = round(fem_robust[, "Std. Error"], 4),
  Ty_le_no_SE_pct  = round((fem_robust[, "Std. Error"] / fem_std_ct[, "Std. Error"] - 1) * 100, 1),
  p_Standard       = signif(fem_std_ct[, "Pr(>|t|)"], 4),
  p_Cluster        = signif(fem_robust[, "Pr(>|t|)"], 4),
  Sao_Standard     = gan_sao_ktl(fem_std_ct[, "Pr(>|t|)"]),
  Sao_Cluster      = gan_sao_ktl(fem_robust[, "Pr(>|t|)"]),
  stringsAsFactors = FALSE
)

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 7: ĐỐI CHIẾU FEM TRƯỚC & SAU KHI CHỮA BỆNH (STANDARD SE vs CLUSTER-SE)\n")
cat("------------------------------------------------------------------------------\n")
print(bang_so_sanh_fem[, c("Bien_so", "Estimate", "SE_Standard", "SE_Cluster",
                           "Ty_le_no_SE_pct", "p_Standard", "p_Cluster",
                           "Sao_Standard", "Sao_Cluster")], row.names = FALSE)
cat("\n[GHI CHÚ QUAN TRỌNG KHI ĐỌC DẤU SAO (*)]:\n")
cat("• Bảng trên và Stargazer dùng quy ước Kinh tế lượng: * p<0.10, ** p<0.05, *** p<0.01.\n")
cat("• Lưu ý: R mặc định trong print(fem_robust) in theo quy ước R (*** <0.001, ** <0.01, * <0.05).\n")
cat("  Vì vậy với lag_Trade (p=0.00299) và lag_log_GDP_pc (p=0.00235), coeftest() hiện '**',\n")
cat("  còn Stargazer hiện '***' (vì p < 0.01). Bản chất p-value là HOÀN TOÀN GIỐNG NHAU!\n")
cat("• Kiểm chứng cốt lõi: Estimate KHÔNG ĐỔI 100%, nhưng SE nở ra (tới +145% ở lag_log_GDP_pc),\n")
cat("  khiến lag_GDP_growth rớt ý nghĩa từ mức 5% (**) xuống chỉ còn mức 10% (*).\n\n")

# Xuất CSV chuẩn Excel (dùng dấu , ngăn cách cột, dấu . thập phân, có UTF-8 BOM hiển thị chuẩn tiếng Việt)
write_excel_csv(bang_so_sanh_fem,
                file.path(dir_tables, "Bang_4.2_So_sanh_FEM_Standard_vs_Cluster.csv"),
                quote = "needed")
xuat_excel_chuan(bang_so_sanh_fem,
                 file.path(dir_tables, "Bang_4.2_So_sanh_FEM_Standard_vs_Cluster.xlsx"),
                 "FEM_Std_vs_Cluster")


# ------------------------------------------------------------------------------
# BƯỚC 8 (NÂNG CẤP GĐ2): XUẤT BẢNG TỔNG HỢP HỒI QUY 4 CỘT BẰNG STARGAZER
# ------------------------------------------------------------------------------
# Xuất 1 bảng đối chiếu duy nhất chuẩn Chương 4 gồm đúng 4 cột:
#   Cột (1): Pooled OLS (gắn cov_cluster_pooled)
#   Cột (2): REM (Standard SE)
#   Cột (3): FEM thường (Standard SE)
#   Cột (4): FEM Cluster-Robust SE (gắn cov_cluster_fem - ĐÃ CHỮA KHUYẾT TẬT)

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 8: XUẤT BẢNG 4.2 TỔNG HỢP HỒI QUY 4 CỘT (STARGAZER)\n")
cat("------------------------------------------------------------------------------\n")

file_stargazer_txt  = file.path(dir_tables, "Bang_4.2_Baseline_stargazer.txt")
file_stargazer_html = file.path(dir_tables, "Bang_4.2_Baseline_stargazer.html")

se_4_cot = list(
  sqrt(diag(cov_cluster_pooled)), # Cột (1): Pooled OLS với Cluster-Robust SE
  NULL,                           # Cột (2): REM với Standard SE
  NULL,                           # Cột (3): FEM thường với Standard SE
  sqrt(diag(cov_cluster_fem))     # Cột (4): FEM với Cluster-Robust SE
)

xuat_stargazer_bang_42 = function(dinh_dang) {
  capture.output(
    stargazer(
      model_pooled, model_rem, model_fem, model_fem,
      se                = se_4_cot,
      type              = dinh_dang,
      digits            = 4,
      title             = "Bảng 4.2: Kết quả ước lượng các mô hình dữ liệu bảng cơ sở (2015-2025)",
      column.labels     = c("Pooled OLS", "REM", "FEM (Standard SE)", "FEM (Cluster-SE)"),
      dep.var.labels    = "Tỷ lệ thất nghiệp năm t (Unemployment, %)",
      covariate.labels  = nhan_bien_stargazer,
      omit.stat         = c("ser"),
      notes             = "Cột (1) và (4) dùng Cluster-Robust SE theo quốc gia (iso3c); Cột (2) và (3) dùng Standard SE.",
      notes.align       = "l"
    )
  )
}

ghi_utf8 = function(dong_text, duong_dan_file) {
  con = file(duong_dan_file, open = "w", encoding = "UTF-8")
  on.exit(close(con), add = TRUE)
  writeLines(dong_text, con = con, useBytes = FALSE)
}

bang_42_txt  = xuat_stargazer_bang_42("text")
bang_42_html = xuat_stargazer_bang_42("html")

# In ra console và lưu file UTF-8 (.txt & .html dán thẳng vào Word)
cat(paste(bang_42_txt, collapse = "\n"), "\n\n")
ghi_utf8(bang_42_txt,  file_stargazer_txt)
ghi_utf8(bang_42_html, file_stargazer_html)


# ------------------------------------------------------------------------------
# BƯỚC 9 (NÂNG CẤP GĐ2): LẬP BẢNG TÓM TẮT KẾT QUẢ 5 KIỂM ĐỊNH (TỰ ĐỘNG TRÍCH XUẤT)
# ------------------------------------------------------------------------------
trich_xuat_kiem_dinh = function(ten_kd, cap_so_sanh, gia_thuyet_h0,
                                ket_qua_htest, loai_stat,
                                ket_luan_neu_bac_bo, ket_luan_neu_khong) {
  stat_val = round(as.numeric(ket_qua_htest$statistic), 4)
  df_str = if (is.null(ket_qua_htest$parameter)) {
    "NA"
  } else {
    paste(paste(names(ket_qua_htest$parameter), ket_qua_htest$parameter, sep = "="), collapse = ", ")
  }
  p_num = as.numeric(ket_qua_htest$p.value)
  p_hien_thi = ifelse(p_num < 2.2e-16, "< 2.2e-16", formatC(p_num, format = "e", digits = 3))
  bac_bo = p_num < 0.05

  data.frame(
    Kiem_dinh        = ten_kd,
    Muc_dich         = cap_so_sanh,
    Gia_thuyet_H0    = gia_thuyet_h0,
    Loai_thong_ke    = loai_stat,
    Gia_tri_thong_ke = stat_val,
    Bac_tu_do        = df_str,
    P_value_chinh_xac = p_num,
    P_value_hien_thi = p_hien_thi,
    Quyet_dinh_5pct  = ifelse(bac_bo, "Bác bỏ H0 (p < 0.05)", "Chưa bác bỏ H0 (p >= 0.05)"),
    Ket_luan         = ifelse(bac_bo, ket_luan_neu_bac_bo, ket_luan_neu_khong),
    stringsAsFactors = FALSE
  )
}

bang_5_kiem_dinh = bind_rows(
  trich_xuat_kiem_dinh(
    "1. F-test (Chow Test)",
    "Chọn mô hình: Pooled OLS vs FEM",
    "Không có tác động cố định riêng của từng quốc gia",
    ftest_res, "F",
    "Chọn FEM (tồn tại đặc thù riêng giữa các quốc gia)",
    "Chọn Pooled OLS"
  ),
  trich_xuat_kiem_dinh(
    "2. Breusch-Pagan LM Test",
    "Chọn mô hình: Pooled OLS vs REM",
    "Không có tác động ngẫu nhiên giữa các quốc gia",
    lmtest_res, "Chi-square",
    "Chọn REM tốt hơn Pooled OLS",
    "Chọn Pooled OLS"
  ),
  trich_xuat_kiem_dinh(
    "3. Hausman Test",
    "Chọn mô hình: FEM vs REM",
    "Đặc thù quốc gia không tương quan với biến giải thích (REM nhất quán)",
    hausman_res, "Chi-square",
    "CHỌN FEM (REM bị chệch do tương quan nội sinh với đặc thù quốc gia)",
    "Chọn REM"
  ),
  trich_xuat_kiem_dinh(
    "4. Breusch-Pagan Test",
    "Chẩn đoán: Phương sai sai số thay đổi",
    "Phương sai sai số đồng nhất (Homoskedasticity)",
    bp_res, "BP (Chi-square)",
    "Có khuyết tật Phương sai sai số thay đổi -> Cần Cluster-Robust SE",
    "Phương sai đồng nhất"
  ),
  trich_xuat_kiem_dinh(
    "5. Breusch-Godfrey / Wooldridge Test",
    "Chẩn đoán: Tự tương quan chuỗi bậc 1",
    "Không có tự tương quan chuỗi trong sai số bảng",
    wool_res, "Chi-square",
    "Có khuyết tật Tự tương quan chuỗi -> Cần Cluster-Robust SE",
    "Không có tự tương quan"
  )
)

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 9: BẢNG TÓM TẮT KẾT QUẢ 5 KIỂM ĐỊNH (TỰ ĐỘNG TRÍCH XUẤT)\n")
cat("------------------------------------------------------------------------------\n")
print(bang_5_kiem_dinh[, c("Kiem_dinh", "Loai_thong_ke", "Gia_tri_thong_ke",
                           "Bac_tu_do", "P_value_hien_thi", "Ket_luan")], row.names = FALSE)
cat("\n")

file_5_kiem_dinh = file.path(dir_tables, "Bang_Tom_tat_5_kiem_dinh.csv")
# Xuất CSV chuẩn Excel (dùng dấu , ngăn cách cột, dấu . thập phân, có UTF-8 BOM hiển thị chuẩn tiếng Việt)
write_excel_csv(bang_5_kiem_dinh, file_5_kiem_dinh, quote = "needed")
xuat_excel_chuan(bang_5_kiem_dinh, file.path(dir_tables, "Bang_Tom_tat_5_kiem_dinh.xlsx"), "Tom_tat_5_kiem_dinh")


# ------------------------------------------------------------------------------
# BƯỚC 10 (TRỰC QUAN HÓA): VẼ 3 BIỂU ĐỒ PNG ĐỘ PHÂN GIẢI CAO (300 DPI)
# ------------------------------------------------------------------------------
# Mục tiêu: Biến các bảng số liệu khô khan thành bằng chứng trực quan dễ thuyết trình:
#   - Hình B1: Tại sao Hausman gạt Pooled OLS & REM để chọn FEM? (Thấy rõ hiện tượng ĐỔI DẤU!)
#   - Hình B2: Chữa bệnh Cluster-SE làm thanh khoảng tin cậy 95% nở ra như thế nào?
#   - Hình B3: Bắt bệnh trực quan & chứng minh cú sốc năm 2020 còn sót lại trong phần dư FEM 1 chiều!

cat("------------------------------------------------------------------------------\n")
cat("BƯỚC 10: XUẤT 3 BIỂU ĐỒ TRỰC QUAN HÓA (300 DPI)\n")
cat("------------------------------------------------------------------------------\n")

# Hàm phụ trích xuất Estimate & KTC 95% (từ coeftest)
trich_he_so_df = function(ct_obj, ten_mo_hinh) {
  mat = unclass(ct_obj)
  df_out = data.frame(
    Bien_so   = rownames(mat),
    Mo_hinh   = ten_mo_hinh,
    Estimate  = mat[, "Estimate"],
    SE        = mat[, "Std. Error"],
    p_value   = mat[, ncol(mat)],
    stringsAsFactors = FALSE
  ) %>%
    filter(Bien_so != "(Intercept)") %>%
    mutate(
      CI_low     = Estimate - 1.96 * SE,
      CI_high    = Estimate + 1.96 * SE,
      Sao        = gan_sao_ktl(p_value),
      Co_y_nghia = ifelse(p_value < 0.05, "Có ý nghĩa (p < 0.05)", "Không ý nghĩa (p >= 0.05)"),
      Ten_bien   = factor(nhan_bien_dep[Bien_so], levels = unname(nhan_bien_dep))
    )
  df_out
}

theme_nckh = theme_minimal(base_size = 11) +
  theme(
    plot.title          = element_text(face = "bold", size = 12.5, color = "#1B263B"),
    plot.subtitle       = element_text(size = 9.5, color = "#415A77", margin = margin(b = 8)),
    plot.caption        = element_text(size = 8.5, color = "#6C757D", hjust = 0),
    plot.title.position = "plot",
    strip.text          = element_text(face = "bold", size = 9.5, color = "#1B263B"),
    strip.background    = element_rect(fill = "#EDF2F7", color = NA),
    panel.grid.minor    = element_blank(),
    legend.position     = "bottom",
    legend.title        = element_blank(),
    plot.background     = element_rect(fill = "white", color = NA),
    plot.margin         = margin(12, 16, 12, 12)
  )

# --- HÌNH B1: SO SÁNH 3 MÔ HÌNH (POOLED OLS vs REM vs FEM CLUSTER-SE) ---
df_b1 = bind_rows(
  trich_he_so_df(pooled_robust,       "Pooled OLS (Cluster-SE)"),
  trich_he_so_df(coeftest(model_rem), "REM (Standard SE)"),
  trich_he_so_df(fem_robust,          "FEM (Cluster-Robust SE)")
) %>%
  mutate(Mo_hinh = factor(Mo_hinh, levels = c(
    "FEM (Cluster-Robust SE)", "REM (Standard SE)", "Pooled OLS (Cluster-SE)"
  )))

p_b1 = ggplot(df_b1, aes(x = Estimate, y = Mo_hinh, color = Mo_hinh)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#DC2626", linewidth = 0.7) +
  geom_errorbar(aes(xmin = CI_low, xmax = CI_high), orientation = "y", width = 0.22, linewidth = 0.85) +
  geom_point(size = 2.8) +
  facet_wrap(~ Ten_bien, scales = "free_x", ncol = 2) +
  scale_color_manual(values = c(
    "FEM (Cluster-Robust SE)" = "#0F766E",
    "REM (Standard SE)"       = "#2563EB",
    "Pooled OLS (Cluster-SE)" = "#D97706"
  )) +
  labs(
    title    = "Hình B1: Đối chiếu hệ số ước lượng (KTC 95%) giữa Pooled OLS, REM và FEM",
    subtitle = paste(
      "Pooled OLS bỏ qua đặc thù quốc gia nên bị ĐỔI DẤU ở Độ mở thương mại (+) và Log GDP/người (+);",
      "FEM khử chệch nội sinh và được kiểm định Hausman lựa chọn.",
      sep = "\n"
    ),
    x        = "Hệ số tác động lên Tỷ lệ thất nghiệp (% điểm)",
    y        = NULL,
    caption  = "Nguồn: Tính toán từ 916 quan sát (89 quốc gia LMICs, 2015–2025). Đường đứt nét đỏ = 0 (không có tác động)."
  ) +
  theme_nckh

file_hinh_b1 = file.path(dir_figures, "Hinh_B1_So_sanh_OLS_REM_FEM.png")
ggsave(file_hinh_b1, plot = p_b1, width = 10.5, height = 8.4, dpi = 300, bg = "white")
cat("[OK] Đã lưu:", file_hinh_b1, "\n")


# --- HÌNH B2: SO SÁNH FEM STANDARD SE vs FEM CLUSTER-ROBUST SE ---
df_b2 = bind_rows(
  trich_he_so_df(fem_std_ct, "FEM thường (Standard SE)"),
  trich_he_so_df(fem_robust, "FEM đã chữa bệnh (Cluster-Robust SE)")
) %>%
  left_join(
    bang_so_sanh_fem %>% select(Bien_so, Ty_le_no_SE_pct),
    by = "Bien_so"
  ) %>%
  group_by(Bien_so) %>%
  mutate(
    span_x = max(CI_high) - min(CI_low),
    x_text = CI_high + 0.03 * span_x
  ) %>%
  ungroup() %>%
  mutate(
    Mo_hinh = factor(Mo_hinh, levels = c(
      "FEM đã chữa bệnh (Cluster-Robust SE)", "FEM thường (Standard SE)"
    )),
    Nhan_ben_canh = ifelse(
      Mo_hinh == "FEM đã chữa bệnh (Cluster-Robust SE)",
      sprintf("SE %+.0f%% | %s", Ty_le_no_SE_pct, ifelse(Sao == "Không", "K.Y.N", Sao)),
      ifelse(Sao == "Không", "K.Y.N", Sao)
    )
  )

p_b2 = ggplot(df_b2, aes(x = Estimate, y = Mo_hinh, color = Mo_hinh)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "#DC2626", linewidth = 0.7) +
  geom_errorbar(aes(xmin = CI_low, xmax = CI_high), orientation = "y", width = 0.22, linewidth = 0.9) +
  geom_point(size = 3) +
  geom_text(aes(x = x_text, label = Nhan_ben_canh),
            hjust = 0, size = 3.0, fontface = "bold", show.legend = FALSE) +
  facet_wrap(~ Ten_bien, scales = "free_x", ncol = 2) +
  scale_x_continuous(expand = expansion(mult = c(0.08, 0.42))) +
  scale_color_manual(values = c(
    "FEM đã chữa bệnh (Cluster-Robust SE)" = "#0F766E",
    "FEM thường (Standard SE)"             = "#64748B"
  )) +
  labs(
    title    = "Hình B2: Tác động của Cluster-Robust SE lên khoảng tin cậy 95% của mô hình FEM",
    subtitle = paste(
      "Điểm ước lượng (Estimate) giữ nguyên 100%, nhưng sai số chuẩn nở rộng: lag_GDP_growth rớt từ ** (5%) xuống * (10%),",
      "chỉ lag_Trade và lag_log_GDP_pc giữ vững ý nghĩa thống kê ở mức 1% (***).",
      sep = "\n"
    ),
    x        = "Hệ số ước lượng và Khoảng tin cậy 95%",
    y        = NULL,
    caption  = "Ghi chú: K.Y.N = Không có ý nghĩa thống kê. Mức ý nghĩa chuẩn kinh tế lượng: * p<0.10, ** p<0.05, *** p<0.01."
  ) +
  theme_nckh

file_hinh_b2 = file.path(dir_figures, "Hinh_B2_So_sanh_FEM_Standard_vs_ClusterSE.png")
ggsave(file_hinh_b2, plot = p_b2, width = 11.2, height = 8.4, dpi = 300, bg = "white")
cat("[OK] Đã lưu:", file_hinh_b2, "\n")


# --- HÌNH B3: DASHBOARD CHẨN ĐOÁN KHUYẾT TẬT & CẦU NỐI SANG TWFE CỦA DŨNG ---
idx_fem = index(model_fem)
df_diag = data.frame(
  iso3c = as.character(idx_fem[["iso3c"]]),
  year  = as.numeric(as.character(idx_fem[["year"]])),
  resid = as.numeric(residuals(model_fem)),
  stringsAsFactors = FALSE
) %>%
  left_join(data_model_df[, c("iso3c", "year", "Unemployment")], by = c("iso3c", "year")) %>%
  mutate(fitted_full = Unemployment - resid) %>%
  arrange(iso3c, year) %>%
  group_by(iso3c) %>%
  mutate(resid_lag1 = ifelse(year - dplyr::lag(year) == 1, dplyr::lag(resid), NA_real_)) %>%
  ungroup()

r_ar1 = cor(df_diag$resid, df_diag$resid_lag1, use = "complete.obs")

# Panel A: Phương sai sai số thay đổi
p_diag_a = ggplot(df_diag, aes(x = fitted_full, y = resid)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#DC2626", linewidth = 0.6) +
  geom_point(alpha = 0.38, size = 1.4, color = "#2563EB") +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, color = "#D97706", linewidth = 0.9) +
  labs(
    title    = sprintf("A. Phương sai thay đổi (BP = %.2f, p = %.2e)",
                       as.numeric(bp_res$statistic), bp_res$p.value),
    subtitle = "Độ phân tán phần dư phình rộng theo mức thất nghiệp dự báo",
    x        = "Giá trị dự báo từ FEM (%)",
    y        = "Phần dư mô hình FEM"
  ) +
  theme_nckh +
  theme(plot.title = element_text(size = 10.5), plot.subtitle = element_text(size = 8.5),
        plot.title.position = "panel")

# Panel B: Tự tương quan bậc 1
p_diag_b = ggplot(filter(df_diag, !is.na(resid_lag1)), aes(x = resid_lag1, y = resid)) +
  geom_hline(yintercept = 0, linetype = "dotted", color = "grey50") +
  geom_vline(xintercept = 0, linetype = "dotted", color = "grey50") +
  geom_point(alpha = 0.38, size = 1.4, color = "#0F766E") +
  geom_smooth(method = "lm", formula = y ~ x, se = TRUE, color = "#DC2626", linewidth = 0.9) +
  labs(
    title    = sprintf("B. Tự tương quan AR(1) (r = %.2f, BG Chi-sq = %.1f, p < 2.2e-16)",
                       r_ar1, as.numeric(wool_res$statistic)),
    subtitle = "Phần dư năm t bám chặt vào phần dư năm t-1 theo đường dốc dương",
    x        = "Phần dư năm trước e(i, t-1)",
    y        = "Phần dư năm hiện tại e(i, t)"
  ) +
  theme_nckh +
  theme(plot.title = element_text(size = 10.5), plot.subtitle = element_text(size = 8.5),
        plot.title.position = "panel")

# Panel C: Sai số trung bình theo năm -> Chứng minh hạn chế của FEM 1 chiều (sốc COVID-19 2020)
df_nam = df_diag %>%
  group_by(year) %>%
  summarise(mean_resid = mean(resid), .groups = "drop") %>%
  mutate(la_covid = ifelse(year == 2020, "Cú sốc COVID-19 (2020)", "Các năm khác"))

p_diag_c = ggplot(df_nam, aes(x = factor(year), y = mean_resid, fill = la_covid)) +
  geom_hline(yintercept = 0, color = "grey40", linewidth = 0.5) +
  geom_col(width = 0.65) +
  geom_text(
    aes(label = sprintf("%+.2f", mean_resid),
        vjust = ifelse(mean_resid >= 0, -0.4, 1.3)),
    size = 3.0, fontface = "bold"
  ) +
  scale_fill_manual(values = c("Cú sốc COVID-19 (2020)" = "#DC2626", "Các năm khác" = "#64748B")) +
  scale_y_continuous(expand = expansion(mult = c(0.18, 0.22))) +
  labs(
    title    = "C. Giới hạn của FEM 1 chiều: Cú sốc chung theo thời gian vẫn còn sót trong phần dư",
    subtitle = "Năm 2020 bật đỉnh +0.77 điểm % thất nghiệp không giải thích được -> Cơ sở bàn giao cho Hoàng Dũng chạy TWFE 2 chiều (effect = 'twoways')",
    x        = "Năm quan sát",
    y        = "Phần dư trung bình theo năm (% điểm)"
  ) +
  theme_nckh +
  theme(plot.title = element_text(size = 10.5), plot.subtitle = element_text(size = 8.8),
        plot.title.position = "panel")

hang_tren = cowplot::plot_grid(p_diag_a, p_diag_b, ncol = 2)
p_b3 = cowplot::plot_grid(hang_tren, p_diag_c, ncol = 1, rel_heights = c(1, 0.95))

title_b3 = cowplot::ggdraw() +
  cowplot::draw_label(
    "Hình B3: Bảng điều khiển chẩn đoán khuyết tật FEM 1 chiều & động lực nâng cấp lên TWFE",
    fontface = "bold", size = 13, color = "#1B263B", x = 0.02, hjust = 0
  )
p_b3_full = cowplot::plot_grid(title_b3, p_b3, ncol = 1, rel_heights = c(0.07, 1))

file_hinh_b3 = file.path(dir_figures, "Hinh_B3_Chan_doan_khuyet_tat_FEM.png")
ggsave(file_hinh_b3, plot = p_b3_full, width = 11.2, height = 8.4, dpi = 300, bg = "white")
cat("[OK] Đã lưu:", file_hinh_b3, "\n\n")


# ------------------------------------------------------------------------------
# BƯỚC 11: ĐÓNG GÓI BÀN GIAO CHO THÀNH VIÊN C (HOÀNG DŨNG) & TỰ KIỂM TRA
# ------------------------------------------------------------------------------
file_ban_giao = file.path(dir_handoff, "B_ban_giao_mo_hinh_baseline.RData")

save(
  model_fem,
  cov_cluster_fem,
  tinh_cluster_se,
  formula_model,
  file = file_ban_giao
)

# Tự kiểm tra lại file .RData vừa đóng gói trong môi trường tách biệt
env_kiem_tra = new.env()
load(file_ban_giao, envir = env_kiem_tra)
doi_tuong_can_co = c("model_fem", "cov_cluster_fem", "tinh_cluster_se", "formula_model")
stopifnot(all(doi_tuong_can_co %in% ls(env_kiem_tra)))

# Kiểm tra hàm tinh_cluster_se() hoạt động trơn tru trên đối tượng bàn giao
stopifnot(all.equal(
  diag(env_kiem_tra$tinh_cluster_se(env_kiem_tra$model_fem)),
  diag(env_kiem_tra$cov_cluster_fem)
))

cat("==============================================================================\n")
cat("   HOÀN TẤT TOÀN BỘ NHIỆM VỤ CODE R GIAI ĐOẠN 2 CỦA THÀNH VIÊN B (PHI HÙNG)  \n")
cat("==============================================================================\n")
cat("Danh sách sản phẩm đã xuất & kiểm tra thành công:\n")
cat("  1. Kiểm chứng đa cộng tuyến (VIF)  :", file_vif_hung, "\n")
cat("  2. Bảng 4.2 (4 cột Stargazer)      :", file_stargazer_txt, "\n")
cat("  3. Bảng 4.2 (Bản HTML dán Word)    :", file_stargazer_html, "\n")
cat("  4. Đối chiếu FEM Std vs Cluster SE :", file.path(dir_tables, "Bang_4.2_So_sanh_FEM_Standard_vs_Cluster.csv"), "\n")
cat("  5. Bảng tóm tắt 5 kiểm định        :", file_5_kiem_dinh, "\n")
cat("  6. Hình B1 (OLS vs REM vs FEM)     :", file_hinh_b1, "\n")
cat("  7. Hình B2 (FEM Std vs Cluster SE) :", file_hinh_b2, "\n")
cat("  8. Hình B3 (Chẩn đoán & Sốc 2020)  :", file_hinh_b3, "\n")
cat("  9. File bàn giao cho Hoàng Dũng    :", file_ban_giao, "\n")
cat("     (Gồm 4 đối tượng: model_fem, cov_cluster_fem, tinh_cluster_se, formula_model)\n")
cat("==============================================================================\n")
