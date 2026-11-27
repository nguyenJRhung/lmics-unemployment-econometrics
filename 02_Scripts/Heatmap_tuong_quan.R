rm(list = ls())

# ---------------------------------------------------------------------
# MỤC 0. CẤU HÌNH (tự động dò thư mục chuẩn GĐ3; chỉnh thủ công nếu cần)
# ---------------------------------------------------------------------
ung_vien_csv <- c(
  "01_Data/panel_clean_final.csv",
  "../01_Data/panel_clean_final.csv",
  "Data/panel_clean_final.csv",
  "panel_clean_final.csv",
  "panel_clean_final2.csv"
)
DUONG_DAN_DU_LIEU <- ung_vien_csv[file.exists(ung_vien_csv)][1]
if (is.na(DUONG_DAN_DU_LIEU)) DUONG_DAN_DU_LIEU <- "01_Data/panel_clean_final.csv"

THU_MUC_XUAT <- if (dir.exists("03_Outputs") || dir.exists("01_Data")) {
  "03_Outputs/output_heatmap"
} else if (dir.exists("../03_Outputs") || dir.exists("../01_Data")) {
  "../03_Outputs/output_heatmap"
} else {
  "output_heatmap"
}

# Ngưỡng đánh giá đa cộng tuyến
NGUONG_CAO  <- 0.8    # |r| >= 0.8 : nghiêm trọng (quy tắc kinh nghiệm của Gujarati)
NGUONG_VUA  <- 0.7    # 0.7 <= |r| < 0.8 : cần theo dõi
VIF_CHU_Y   <- 5      # VIF >= 5  : cần chú ý
VIF_NGHIEM  <- 10     # VIF >= 10 : nghiêm trọng

TEN_COT_THU_CONG <- c()

# ---------------------------------------------------------------------
# MỤC 1. NẠP THƯ VIỆN
# ---------------------------------------------------------------------
if (!requireNamespace("corrplot", quietly = TRUE)) install.packages("corrplot")
library(corrplot)

dir.create(THU_MUC_XUAT, showWarnings = FALSE, recursive = TRUE)

# Hàm ghi CSV UTF-8 có BOM (để Excel hiển thị đúng tiếng Việt).
# Lưu ý: write.csv(fileEncoding = "UTF-8-BOM") gây lỗi "invalid connection" nên không dùng.
ghi_csv <- function(x, file, row.names = TRUE, ...) {
  tam <- tempfile(fileext = ".csv")
  write.csv(x, tam, row.names = row.names, fileEncoding = "UTF-8")
  noi_dung <- readBin(tam, "raw", file.size(tam))
  writeBin(c(as.raw(c(0xEF, 0xBB, 0xBF)), noi_dung), file)
  unlink(tam)
}

# ---------------------------------------------------------------------
# MỤC 2. NẠP DỮ LIỆU
# ---------------------------------------------------------------------
if (grepl("\\.csv$", DUONG_DAN_DU_LIEU, ignore.case = TRUE)) {
  # Tự nhận dạng định dạng: file xuất từ Excel VN dùng dấu ";" và thập phân ","
  dong1 <- readLines(DUONG_DAN_DU_LIEU, n = 1, warn = FALSE)
  if (grepl(";", dong1)) {
    panel <- read.csv2(DUONG_DAN_DU_LIEU, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  } else {
    panel <- read.csv(DUONG_DAN_DU_LIEU, stringsAsFactors = FALSE, fileEncoding = "UTF-8-BOM")
  }
} else {
  env <- new.env()
  ten_obj <- load(DUONG_DAN_DU_LIEU, envir = env)
  la_df   <- vapply(ten_obj, function(x) is.data.frame(get(x, envir = env)), logical(1))
  if (!any(la_df)) stop("File .RData không chứa data.frame nào. Các đối tượng có: ",
                        paste(ten_obj, collapse = ", "))
  ten_df <- ten_obj[la_df]
  chon   <- if ("panel_clean_final" %in% ten_df) "panel_clean_final" else ten_df[1]
  panel  <- as.data.frame(get(chon, envir = env))
  cat("Đã nạp đối tượng:", chon, "\n")
}
cat("Kích thước dữ liệu:", nrow(panel), "dòng x", ncol(panel), "cột\n")
if (nrow(panel) != 921) {
  warning("Số dòng = ", nrow(panel), " (kế hoạch ghi 921). Hãy kiểm tra đã nạp đúng file panel_clean_final chưa!")
}

# ---------------------------------------------------------------------
# MỤC 3. NHẬN DIỆN 8 BIẾN GỐC
# ---------------------------------------------------------------------
# 8 biến: Unemployment + 7 biến giải thích (GDP_growth, ln_GDP_pc, Inflation, FDI, Trade, FLFP, Credit)
mau_ten <- list(
  # Hỗ trợ cả tên cột trong panel_clean_final.csv lẫn bản rút gọn (unemp, gdp_g, ...)
  Unemployment = c("^unemp$", "^Unemployment$", "unemp"),
  GDP_growth   = c("^gdp_g$", "^GDP_growth$", "gdp.*growth"),
  ln_GDP_pc    = c("^ln_GDP_pc$", "^ln_gdp", "log.*gdp"),
  Inflation    = c("^infl$", "^Inflation$", "infl", "cpi"),
  FDI          = c("^fdi$", "^FDI$"),
  Trade        = c("^trade$", "^Trade$", "open"),
  FLFP         = c("^flfp$", "^FLFP$", "^Female_LFPR$", "female", "fem.*lab"),
  Credit       = c("^credit$", "^Credit$", "^Credit_private$", "credit")
)

tim_cot <- function(khoa) {
  if (khoa %in% names(TEN_COT_THU_CONG)) return(unname(TEN_COT_THU_CONG[khoa]))
  nm <- names(panel)
  nm <- nm[!grepl("^lag_", nm, ignore.case = TRUE)]       # bỏ các biến trễ
  for (pt in mau_ten[[khoa]]) {
    k <- grep(pt, nm, ignore.case = TRUE, value = TRUE)
    if (length(k) >= 1) return(k[1])
  }
  NA_character_
}

cot <- vapply(names(mau_ten), tim_cot, character(1))
cat("\n--- Ánh xạ tên biến (kiểm tra bằng mắt!) ---\n")
print(cot)
if (anyNA(cot) || any(!cot %in% names(panel))) {
  cat("\nCác cột có trong dữ liệu:\n"); print(names(panel))
  stop("Không tự nhận diện được hết 8 biến. Hãy điền TEN_COT_THU_CONG ở MỤC 0.")
}

d <- panel[, unname(cot), drop = FALSE]
names(d) <- names(cot)
d[] <- lapply(d, as.numeric)

bien_giai_thich <- setdiff(names(cot), "Unemployment")   # 7 biến giải thích

nhan <- c(GDP_growth = "GDP growth", ln_GDP_pc = "ln(GDP per capita)",
          Inflation = "Inflation", FDI = "FDI (net)",
          Trade = "Trade openness", FLFP = "Female LFP", Credit = "Private credit")

# ---------------------------------------------------------------------
# MỤC 4. MA TRẬN TƯƠNG QUAN PEARSON CỦA 7 BIẾN GIẢI THÍCH
# ---------------------------------------------------------------------
dx    <- d[, bien_giai_thich]
dx_cc <- dx[complete.cases(dx), ]
cat("\nSố quan sát dùng tính tương quan (đủ 7 biến):", nrow(dx_cc), "\n")

R <- cor(dx_cc, method = "pearson")
P <- cor.mtest(dx_cc, conf.level = 0.95)$p
dimnames(P) <- dimnames(R)

ghi_csv(round(R, 4), file.path(THU_MUC_XUAT, "Ma_tran_tuong_quan_Pearson.csv"),
          fileEncoding = "UTF-8-BOM")
ghi_csv(signif(P, 4), file.path(THU_MUC_XUAT, "Ma_tran_p_value.csv"),
          fileEncoding = "UTF-8-BOM")

# Kiểm tra độ vững: tương quan hạng Spearman (ít nhạy với giá trị ngoại lai của FDI, Inflation)
R_sp <- cor(dx_cc, method = "spearman")
ghi_csv(round(R_sp, 4), file.path(THU_MUC_XUAT, "Ma_tran_tuong_quan_Spearman.csv"),
          fileEncoding = "UTF-8-BOM")

# ---------------------------------------------------------------------
# MỤC 5. LIỆT KÊ TỪNG CẶP BIẾN, XẾP THEO |r| GIẢM DẦN
# ---------------------------------------------------------------------
ij  <- which(upper.tri(R), arr.ind = TRUE)
cap <- data.frame(
  Bien_1  = rownames(R)[ij[, 1]],
  Bien_2  = colnames(R)[ij[, 2]],
  r       = R[ij],
  p_value = P[ij],
  r_Spearman = R_sp[ij],
  stringsAsFactors = FALSE
)
cap$abs_r <- abs(cap$r)
cap <- cap[order(-cap$abs_r), ]
cap$Muc_do <- ifelse(cap$abs_r >= NGUONG_CAO, "Vượt ngưỡng 0.8 (nghiêm trọng)",
              ifelse(cap$abs_r >= NGUONG_VUA, "Cao (0.7-0.8): theo dõi",
              ifelse(cap$abs_r >= 0.5,        "Vừa (0.5-0.7)", "Thấp (<0.5)")))
rownames(cap) <- NULL
ghi_csv(cap, file.path(THU_MUC_XUAT, "Cac_cap_bien_xep_theo_tuong_quan.csv"),
          row.names = FALSE, fileEncoding = "UTF-8-BOM")

cap_max_duong <- cap[which.max(cap$r), ]          # r dương lớn nhất
cap_min_am    <- cap[which.min(cap$r), ]          # r âm nhất (nhỏ nhất theo dấu)
cap_max_abs   <- cap[1, ]                         # |r| lớn nhất
cap_min_abs   <- cap[nrow(cap), ]                 # |r| nhỏ nhất (gần 0 nhất)
cap_vuot      <- cap[cap$abs_r >= NGUONG_CAO, ]
cap_theo_doi  <- cap[cap$abs_r >= NGUONG_VUA & cap$abs_r < NGUONG_CAO, ]

# ---------------------------------------------------------------------
# MỤC 6. CHẨN ĐOÁN ĐA CỘNG TUYẾN: VIF & CHỈ SỐ ĐIỀU KIỆN
# ---------------------------------------------------------------------
# VIF_j = phần tử đường chéo j của nghịch đảo ma trận tương quan = 1/(1 - R2_j)
vif <- diag(solve(R))
bang_vif <- data.frame(
  Bien = names(vif),
  VIF  = round(as.numeric(vif), 3),
  Tolerance = round(1 / as.numeric(vif), 3),
  Danh_gia = ifelse(vif >= VIF_NGHIEM, "Nghiêm trọng (>=10)",
             ifelse(vif >= VIF_CHU_Y,  "Cần chú ý (5-10)", "Ổn (<5)")),
  stringsAsFactors = FALSE
)
bang_vif <- bang_vif[order(-bang_vif$VIF), ]
ghi_csv(bang_vif, file.path(THU_MUC_XUAT, "Bang_VIF.csv"),
          row.names = FALSE, fileEncoding = "UTF-8-BOM")

ev        <- eigen(R, symmetric = TRUE)$values
chi_so_dk <- sqrt(max(ev) / min(ev))    # condition index (>30: nghi ngờ đa cộng tuyến nặng)

# ---------------------------------------------------------------------
# MỤC 7. VẼ HEATMAP CHÍNH (SẢN PHẨM BẮT BUỘC) - 300 dpi
# ---------------------------------------------------------------------
bang_mau <- colorRampPalette(c("#B2182B", "#EF8A62", "#FFFFFF", "#67A9CF", "#2166AC"))(200)

ve_heatmap <- function(M, file, tieu_de) {
  M2 <- M
  dimnames(M2) <- list(unname(nhan[rownames(M)]), unname(nhan[colnames(M)]))
  png(file, width = 2400, height = 2200, res = 300)
  corrplot(M2, method = "color", type = "lower", diag = FALSE,
           col = bang_mau, col.lim = c(-1, 1),
           addCoef.col = "black", number.cex = 0.85,
           tl.col = "black", tl.cex = 0.9, tl.srt = 45,
           cl.cex = 0.8, title = tieu_de, mar = c(0, 0, 2, 0))
  dev.off()
}

ve_heatmap(R, file.path(THU_MUC_XUAT, "Heatmap_tuong_quan.png"),
           paste0("Pearson correlations, explanatory variables (N = ", nrow(dx_cc), ")"))

# ---------------------------------------------------------------------
# MỤC 8. (BỔ SUNG) HEATMAP "WITHIN" - SAU KHI TRỪ TRUNG BÌNH TỪNG QUỐC GIA
# Lý do: FEM/TWFE chỉ dùng biến thiên trong nội bộ từng nước, nên tương quan
#        within mới phản ánh sát nguy cơ đa cộng tuyến của mô hình thật.
# ---------------------------------------------------------------------
cot_id <- intersect(c("iso3c", "iso3", "country_code", "country"), names(panel))
R_within <- NULL
if (length(cot_id) > 0) {
  id  <- panel[[cot_id[1]]]
  dd  <- cbind(id = id, dx)
  dd  <- dd[complete.cases(dd), ]
  dw  <- dd[, bien_giai_thich]
  for (v in bien_giai_thich) dw[[v]] <- dd[[v]] - ave(dd[[v]], dd$id, FUN = mean)
  R_within <- cor(dw)
  ghi_csv(round(R_within, 4), file.path(THU_MUC_XUAT, "Ma_tran_tuong_quan_within.csv"),
            fileEncoding = "UTF-8-BOM")
  ve_heatmap(R_within, file.path(THU_MUC_XUAT, "Heatmap_tuong_quan_within_BO_SUNG.png"),
             "Within-country correlation matrix (country means removed)")
  vif_w <- diag(solve(R_within))
  ghi_csv(data.frame(Bien = names(vif_w), VIF_within = round(as.numeric(vif_w), 3)),
            file.path(THU_MUC_XUAT, "Bang_VIF_within.csv"), row.names = FALSE,
            fileEncoding = "UTF-8-BOM")
} else {
  cat("Không thấy cột mã quốc gia -> bỏ qua heatmap within (không bắt buộc).\n")
}

# ---------------------------------------------------------------------
# MỤC 9. (BỔ SUNG) TƯƠNG QUAN CỦA TỪNG BIẾN GIẢI THÍCH VỚI THẤT NGHIỆP
# (để đối chiếu với đồ thị Okun / Phillips)
# ---------------------------------------------------------------------
dtn <- d[complete.cases(d), ]
tq_u <- data.frame(
  Bien = bien_giai_thich,
  r_voi_Unemployment = round(sapply(bien_giai_thich, function(v) cor(dtn[[v]], dtn$Unemployment)), 4),
  p_value = signif(sapply(bien_giai_thich, function(v) cor.test(dtn[[v]], dtn$Unemployment)$p.value), 4),
  row.names = NULL
)
ghi_csv(tq_u, file.path(THU_MUC_XUAT, "Tuong_quan_voi_Unemployment.csv"),
          row.names = FALSE, fileEncoding = "UTF-8-BOM")

# Hàm xuất Excel gốc (.xlsx) nhiều sheet chuyên nghiệp
xuat_excel_chuan <- function(danh_sach_sheet, duong_dan_xlsx) {
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    tryCatch(install.packages("openxlsx", quiet = TRUE), error = function(e) NULL)
  }
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    warning("Chưa có gói 'openxlsx'. Tạm bỏ qua xuất XLSX: ", duong_dan_xlsx)
    return(invisible(FALSE))
  }
  wb <- openxlsx::createWorkbook()
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Segoe UI")
  st_hdr  <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10.5, fontColour = "#FFFFFF", textDecoration = "bold", fgFill = "#1B365D", halign = "center", valign = "center", wrapText = TRUE, border = "TopBottomLeftRight", borderColour = "#2C4D75")
  st_even <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#FFFFFF", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  st_odd  <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F", fgFill = "#F7FAFD", border = "TopBottomLeftRight", borderColour = "#D9E1EC")
  for (sh_raw in names(danh_sach_sheet)) {
    sh <- substr(gsub("[/:*?<>|]", "_", sh_raw), 1, 31)
    df <- as.data.frame(danh_sach_sheet[[sh_raw]], stringsAsFactors = FALSE)
    openxlsx::addWorksheet(wb, sh)
    openxlsx::writeData(wb, sheet = sh, x = df, startRow = 1, startCol = 1, borders = "none")
    openxlsx::addStyle(wb, sh, st_hdr, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
    openxlsx::setRowHeights(wb, sh, rows = 1, heights = 26)
    if (nrow(df) > 0) {
      r_all <- 2:(nrow(df) + 1)
      if (any(r_all %% 2 == 0)) openxlsx::addStyle(wb, sh, st_even, rows = r_all[r_all %% 2 == 0], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
      if (any(r_all %% 2 == 1)) openxlsx::addStyle(wb, sh, st_odd,  rows = r_all[r_all %% 2 == 1], cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
      openxlsx::setRowHeights(wb, sh, rows = r_all, heights = 20)
      for (j in seq_len(ncol(df))) {
        if (is.numeric(df[[j]])) {
          fmt <- if (sh %in% c("Pearson", "Spearman", "Within")) "0.0000" else if (sh == "P_value" || grepl("p_val", tolower(names(df)[j]))) "0.0000" else "0.000"
          openxlsx::addStyle(wb, sh, openxlsx::createStyle(numFmt = fmt), rows = r_all, cols = j, gridExpand = TRUE, stack = TRUE)
        }
      }
    }
    openxlsx::freezePane(wb, sh, firstRow = TRUE)
    openxlsx::addFilter(wb, sh, rows = 1, cols = seq_len(ncol(df)))
    openxlsx::setColWidths(wb, sh, cols = seq_len(ncol(df)), widths = "auto")
  }
  openxlsx::saveWorkbook(wb, duong_dan_xlsx, overwrite = TRUE)
  invisible(TRUE)
}

ds_sheets_xlsx <- list(
  Bang_VIF           = bang_vif,
  Tuong_quan_Unemp   = tq_u,
  Cac_cap_tuong_quan = cap,
  Pearson            = cbind(Bien = rownames(R), as.data.frame(round(R, 4)), stringsAsFactors = FALSE),
  Spearman           = cbind(Bien = rownames(R_sp), as.data.frame(round(R_sp, 4)), stringsAsFactors = FALSE),
  P_value            = cbind(Bien = rownames(P), as.data.frame(signif(P, 4)), stringsAsFactors = FALSE)
)
if (!is.null(R_within)) {
  ds_sheets_xlsx$Bang_VIF_within <- data.frame(Bien = names(vif_w), VIF_within = round(as.numeric(vif_w), 3), stringsAsFactors = FALSE)
  ds_sheets_xlsx$Within          <- cbind(Bien = rownames(R_within), as.data.frame(round(R_within, 4)), stringsAsFactors = FALSE)
}
xuat_excel_chuan(ds_sheets_xlsx, file.path(THU_MUC_XUAT, "Tong_hop_Tuong_quan_va_VIF.xlsx"))

# ---------------------------------------------------------------------
# MỤC 10. TỰ ĐỘNG SOẠN TIN NHẮN CẢNH BÁO SỚM GỬI PHI HÙNG
# ---------------------------------------------------------------------
dinh_dang_cap <- function(x) sprintf("%s - %s (r = %.3f)", x$Bien_1, x$Bien_2, x$r)

if (nrow(cap_vuot) > 0) {
  ket_luan <- paste0("CÓ ", nrow(cap_vuot), " cặp vượt ngưỡng |r| >= ", NGUONG_CAO, ":\n  ",
                     paste(apply(cap_vuot, 1, function(z)
                       sprintf("%s - %s (r = %.3f)", z["Bien_1"], z["Bien_2"], as.numeric(z["r"]))),
                       collapse = "\n  "),
                     "\n=> Hùng cần cân nhắc bỏ/gộp biến hoặc báo cáo VIF khi chốt mô hình.")
} else {
  ket_luan <- paste0("KHÔNG có cặp nào vượt ngưỡng |r| >= ", NGUONG_CAO,
                     ". Chưa thấy dấu hiệu đa cộng tuyến nghiêm trọng giữa các cặp biến.")
}
theo_doi <- if (nrow(cap_theo_doi) > 0)
  paste0("Cặp cần theo dõi (0.7 <= |r| < 0.8): ",
         paste(apply(cap_theo_doi, 1, function(z)
           sprintf("%s - %s (r = %.3f)", z["Bien_1"], z["Bien_2"], as.numeric(z["r"]))),
           collapse = "; "), ".") else "Không có cặp nào ở mức 0.7-0.8."

vif_max <- bang_vif[1, ]

tin_nhan <- paste0(
  "CẢNH BÁO SỚM ĐA CỘNG TUYẾN - GĐ2 (Kim Chi gửi Phi Hùng)\n",
  "Dữ liệu: panel_clean_final, ", nrow(dx_cc), " quan sát đủ 7 biến giải thích.\n\n",
  "1) Cặp tương quan dương lớn nhất : ", dinh_dang_cap(cap_max_duong), "\n",
  "2) Cặp tương quan âm mạnh nhất   : ", dinh_dang_cap(cap_min_am), "\n",
  "3) Cặp có |r| lớn nhất           : ", dinh_dang_cap(cap_max_abs), "\n",
  "4) Cặp có |r| nhỏ nhất (gần 0)   : ", dinh_dang_cap(cap_min_abs), "\n\n",
  "5) ", ket_luan, "\n",
  "6) ", theo_doi, "\n\n",
  "7) VIF lớn nhất: ", vif_max$Bien, " = ", vif_max$VIF, " (", vif_max$Danh_gia, "). ",
  "Chỉ số điều kiện (condition index) = ", round(chi_so_dk, 2), ".\n",
  "File đính kèm: Heatmap_tuong_quan.png, Bang_VIF.csv, Cac_cap_bien_xep_theo_tuong_quan.csv.\n"
)
con <- file(file.path(THU_MUC_XUAT, "Canh_bao_som_cho_Hung.txt"), open = "w", encoding = "UTF-8")
writeLines(tin_nhan, con); close(con)

# ---------------------------------------------------------------------
# MỤC 11. IN TÓM TẮT RA CONSOLE
# ---------------------------------------------------------------------
cat("\n==================== KẾT QUẢ TÓM TẮT ====================\n")
cat(tin_nhan)
cat("\n--- Bảng VIF ---\n");            print(bang_vif, row.names = FALSE)
cat("\n--- 5 cặp |r| lớn nhất ---\n");  print(head(cap[, c("Bien_1", "Bien_2", "r", "p_value", "Muc_do")], 5), row.names = FALSE)
cat("\nĐã lưu toàn bộ sản phẩm trong thư mục:", normalizePath(THU_MUC_XUAT), "\n")

