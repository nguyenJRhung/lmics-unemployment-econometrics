# ==============================================================================
# TIỆN ÍCH XUẤT FILE CSV (CHUẨN DẤU PHẨY UTF-8 BOM) & EXCEL (.XLSX) CHUYÊN NGHIỆP
# Đề tài: Các yếu tố kinh tế vĩ mô liên quan đến thất nghiệp tại LMICs (2015–2025)
# Mục đích: Khắc phục triệt để lỗi dấu chấm phẩy (;) khi mở bằng Excel quy ước
#           dấu phẩy (,), đồng thời tạo bảng Excel (.xlsx) định dạng sẵn sàng
#           trình bày báo cáo & in ấn.
# ==============================================================================

# 1. Xuất CSV chuẩn Excel quy ước dấu phẩy (,), thập phân chấm (.), UTF-8 BOM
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

# 2. Xuất Excel gốc (.xlsx) định dạng chuyên nghiệp (1 sheet hoặc nhiều sheet)
xuat_excel_chuan = function(du_lieu, duong_dan_xlsx, ten_sheet = "Data") {
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    tryCatch(install.packages("openxlsx", quiet = TRUE), error = function(e) NULL)
  }
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    warning("Chưa có gói 'openxlsx' (cần mạng để cài lần đầu). Tạm bỏ qua xuất XLSX: ", duong_dan_xlsx)
    return(invisible(FALSE))
  }
  dir.create(dirname(duong_dan_xlsx), recursive = TRUE, showWarnings = FALSE)

  danh_sach = if (is.data.frame(du_lieu)) {
    setNames(list(du_lieu), substr(ten_sheet, 1, 31))
  } else {
    du_lieu
  }

  wb = openxlsx::createWorkbook()
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Segoe UI")

  style_hdr = openxlsx::createStyle(
    fontName = "Segoe UI", fontSize = 10.5, fontColour = "#FFFFFF",
    textDecoration = "bold", fgFill = "#1B365D",
    halign = "center", valign = "center", wrapText = TRUE,
    border = "TopBottomLeftRight", borderColour = "#2C4D75"
  )
  style_even = openxlsx::createStyle(
    fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F",
    fgFill = "#FFFFFF", valign = "center",
    border = "TopBottomLeftRight", borderColour = "#D9E1EC"
  )
  style_odd = openxlsx::createStyle(
    fontName = "Segoe UI", fontSize = 10, fontColour = "#1F1F1F",
    fgFill = "#F7FAFD", valign = "center",
    border = "TopBottomLeftRight", borderColour = "#D9E1EC"
  )

  for (sh_raw in names(danh_sach)) {
    sh = substr(gsub("[/:*?<>|]", "_", sh_raw), 1, 31)
    df = as.data.frame(danh_sach[[sh_raw]], stringsAsFactors = FALSE)
    openxlsx::addWorksheet(wb, sh)
    openxlsx::writeData(wb, sheet = sh, x = df, startRow = 1, startCol = 1, borders = "none")
    openxlsx::addStyle(wb, sheet = sh, style = style_hdr, rows = 1, cols = seq_len(ncol(df)), gridExpand = TRUE)
    openxlsx::setRowHeights(wb, sheet = sh, rows = 1, heights = 26)

    if (nrow(df) > 0) {
      rows_all  = 2:(nrow(df) + 1)
      even_rows = rows_all[rows_all %% 2 == 0]
      odd_rows  = rows_all[rows_all %% 2 == 1]
      if (length(even_rows) > 0) {
        openxlsx::addStyle(wb, sheet = sh, style = style_even, rows = even_rows, cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
      }
      if (length(odd_rows) > 0) {
        openxlsx::addStyle(wb, sheet = sh, style = style_odd, rows = odd_rows, cols = seq_len(ncol(df)), gridExpand = TRUE, stack = TRUE)
      }
      openxlsx::setRowHeights(wb, sheet = sh, rows = rows_all, heights = 20)

      for (j in seq_len(ncol(df))) {
        col_nm = tolower(names(df)[j])
        if (is.numeric(df[[j]])) {
          fmt = if (col_nm == "year") {
            "0"
          } else if (all(is.na(df[[j]]) | df[[j]] == floor(df[[j]]))) {
            "#,##0"
          } else if (grepl("p_val|p_standard|p_cluster", col_nm)) {
            "0.0000"
          } else if (grepl("estimate|se_|^r$|abs_r|spearman|voi_|gia_tri", col_nm)) {
            "0.0000"
          } else {
            "0.000"
          }
          openxlsx::addStyle(
            wb, sheet = sh,
            style = openxlsx::createStyle(numFmt = fmt),
            rows = rows_all, cols = j, gridExpand = TRUE, stack = TRUE
          )
        }
      }
    }
    openxlsx::freezePane(wb, sheet = sh, firstRow = TRUE)
    openxlsx::addFilter(wb, sheet = sh, rows = 1, cols = seq_len(ncol(df)))
    openxlsx::setColWidths(wb, sheet = sh, cols = seq_len(ncol(df)), widths = "auto")
  }

  openxlsx::saveWorkbook(wb, duong_dan_xlsx, overwrite = TRUE)
  invisible(TRUE)
}
