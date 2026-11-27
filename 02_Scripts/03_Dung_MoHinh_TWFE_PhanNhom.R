# Tự động dò đường dẫn chuẩn trong cấu trúc GĐ3 (có thể gán cứng nếu chạy ở máy riêng)
ung_vien_input <- c(
  "01_Data/data_model_df.csv",
  "../01_Data/data_model_df.csv",
  "Data/data_model_df.csv",
  "data_model_df.csv"
)
input_file <- ung_vien_input[file.exists(ung_vien_input)][1]
if (is.na(input_file)) stop("Không tìm thấy data_model_df.csv! Hãy đặt Working Directory tại GĐ3/Data hoặc 02_Scripts.")

root_dir <- if (dir.exists("03_Outputs") || dir.exists("01_Data")) {
  "."
} else if (dir.exists("../03_Outputs") || dir.exists("../01_Data")) {
  ".."
} else {
  "."
}
dir_tables  <- file.path(root_dir, "03_Outputs", "Tables")
dir_handoff <- file.path(root_dir, "03_Outputs", "Handoff_RData")
output_dir  <- dir_tables

library(plm)
library(lmtest)
library(stargazer)

# Đọc linh hoạt cả CSV chuẩn dấu phẩy UTF-8 BOM lẫn CSV cũ dấu chấm phẩy
dong_dau <- readLines(input_file, n = 1, warn = FALSE, encoding = "UTF-8")
read_input <- if (length(dong_dau) > 0 && grepl(";", dong_dau)) {
  function(f, ...) read.csv2(f, fileEncoding = "UTF-8-BOM", ...)
} else {
  function(f, ...) read.csv(f, fileEncoding = "UTF-8-BOM", ...)
}
data_model_df <- read_input(input_file, stringsAsFactors = FALSE, na.strings = character())
formula_model <- Unemployment ~ lag_GDP_growth + lag_Inflation + lag_FDI +
  lag_Trade + lag_Female_LFPR + lag_Credit_private + lag_log_GDP_pc
variables <- all.vars(formula_model)

stopifnot(
  all(c("iso3c", "year", "income", variables) %in% names(data_model_df)),
  !anyNA(data_model_df[c("iso3c", "year", "income")]),
  !anyDuplicated(data_model_df[c("iso3c", "year")]),
  all(vapply(data_model_df[variables], function(x) is.numeric(x) && all(is.finite(x)), logical(1))),
  all(data_model_df$income %in% c("Low income", "Lower middle income", "Upper middle income"))
)
data_model_df <- data_model_df[order(data_model_df$iso3c, data_model_df$year), ]
rownames(data_model_df) <- NULL
data_low <- subset(data_model_df, income == "Low income")
data_middle <- subset(data_model_df, income %in% c("Lower middle income", "Upper middle income"))

chay_twfe <- function(data) {
  plm(formula_model, data = pdata.frame(data, index = c("iso3c", "year")),
    model = "within", effect = "twoways")
}
model_twfe <- chay_twfe(data_model_df)
model_twfe_low <- chay_twfe(data_low)
model_twfe_middle <- chay_twfe(data_middle)
models <- list(Full = model_twfe, Low = model_twfe_low, Middle = model_twfe_middle)

# Giữ cách tính SE và p-value nhất quán với baseline của nhóm.
tinh_cluster_se <- function(model) {
  plm::vcovHC(model, method = "arellano", type = "HC1", cluster = "group")
}
covariances <- lapply(models, tinh_cluster_se)
results <- Map(function(model, covariance) {
  lmtest::coeftest(model, vcov. = covariance, df = df.residual(model))
}, models, covariances)
cov_cluster_twfe <- covariances$Full
cov_cluster_low <- covariances$Low
cov_cluster_middle <- covariances$Middle
result_twfe <- results$Full
result_low <- results$Low
result_middle <- results$Middle
observations <- vapply(models, nobs, integer(1))
clusters <- vapply(models, function(model) length(unique(plm::index(model)[[1]])), integer(1))

table_text <- capture.output(stargazer(
  model_twfe, model_twfe_low, model_twfe_middle,
  type = "text", title = "TWFE: Full, Low income, Middle income",
  column.labels = c("Full", "Low", "Middle"), dep.var.labels = "Unemployment (%)",
  digits = 4, se = lapply(results, function(x) x[, 2]),
  t = lapply(results, function(x) x[, 3]), p = lapply(results, function(x) x[, 4]),
  t.auto = FALSE, p.auto = FALSE, star.cutoffs = c(0.1, 0.05, 0.01),
  add.lines = list(c("Country FE", rep("Yes", 3)), c("Year FE", rep("Yes", 3)),
    c("Country clusters", clusters), c("SE", rep("HC1 / country", 3)),
    c("t-test df (residual)", vapply(models, df.residual, numeric(1)))),
  omit.stat = c("f", "ser", "adj.rsq"), notes.append = FALSE,
  notes = c("* p<0.10; ** p<0.05; *** p<0.01.",
    "SE: Arellano HC1, country clusters; t(df.residual); within R-squared.",
    paste0("Low-income country clusters: ", clusters["Low"], "."))))
stopifnot(!any(grepl("% Error:", table_text, fixed = TRUE)),
  any(grepl("lag_GDP_growth", table_text, fixed = TRUE)))

header <- c("BẢNG 4.3. TWFE PHÂN NHÓM THU NHẬP",
  paste("Đầu vào:", basename(input_file)),
  paste0("Số quan sát Full/Low/Middle: ", paste(observations, collapse = "/"), "."),
  "Middle gộp Lower middle income và Upper middle income.",
  "Các cột lag_* được lấy nguyên từ input; script không tạo lại hoặc kiểm tra năm nguồn của lag.")
run_metadata <- list(input_file = normalizePath(input_file),
  input_md5 = tools::md5sum(input_file), observations = observations, clusters = clusters,
  covariance = 'Arellano HC1, cluster="group"', p_value = "Student t, df.residual(model)",
  lag_note = "Dùng các biến trễ có sẵn trong input; chưa kiểm tra năm nguồn của lag.")

ghi_csv_chuan <- function(du_lieu, duong_dan_csv, row_names = FALSE) {
  dir.create(dirname(duong_dan_csv), recursive = TRUE, showWarnings = FALSE)
  tam <- tempfile(fileext = ".csv")
  write.csv(du_lieu, file = tam, row.names = row_names, fileEncoding = "UTF-8", na = "")
  noi_dung <- readBin(tam, what = "raw", n = file.info(tam)$size)
  unlink(tam)
  bom <- as.raw(c(0xEF, 0xBB, 0xBF))
  if (length(noi_dung) >= 3 && identical(noi_dung[1:3], bom)) writeBin(noi_dung, duong_dan_csv) else writeBin(c(bom, noi_dung), duong_dan_csv)
}

xuat_excel_chuan <- function(du_lieu, duong_dan_xlsx, ten_sheet = "TWFE_PhanNhom") {
  if (!requireNamespace("openxlsx", quietly = TRUE)) tryCatch(install.packages("openxlsx", quiet = TRUE), error = function(e) NULL)
  if (!requireNamespace("openxlsx", quietly = TRUE)) {
    warning("Chưa có gói 'openxlsx'. Tạm bỏ qua xuất XLSX: ", duong_dan_xlsx)
    return(invisible(FALSE))
  }
  wb <- openxlsx::createWorkbook()
  openxlsx::modifyBaseFont(wb, fontSize = 10, fontName = "Segoe UI")
  sh <- substr(gsub("[/:*?<>|]", "_", ten_sheet), 1, 31)
  df <- as.data.frame(du_lieu, stringsAsFactors = FALSE)
  openxlsx::addWorksheet(wb, sh)
  openxlsx::writeData(wb, sheet = sh, x = df, startRow = 1, startCol = 1, borders = "none")
  st_hdr  <- openxlsx::createStyle(fontName = "Segoe UI", fontSize = 10.5, fontColour = "#FFFFFF", textDecoration = "bold", fgFill = "#1B365D", halign = "center", valign = "center", wrapText = TRUE, border = "TopBottomLeftRight", borderColour = "#2C4D75")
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
        fmt <- if (grepl("obs|clusters", tolower(names(df)[j]))) "#,##0" else "0.0000"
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

sao_sig <- function(p) ifelse(p < 0.01, "***", ifelse(p < 0.05, "**", ifelse(p < 0.10, "*", "")))
bang_43_df <- data.frame(
  Bien_so         = rownames(result_twfe),
  Full_Estimate   = round(result_twfe[, 1], 4),
  Full_SE         = round(result_twfe[, 2], 4),
  Full_p          = signif(result_twfe[, 4], 4),
  Full_Sig        = sao_sig(result_twfe[, 4]),
  Low_Estimate    = round(result_low[, 1], 4),
  Low_SE          = round(result_low[, 2], 4),
  Low_p           = signif(result_low[, 4], 4),
  Low_Sig         = sao_sig(result_low[, 4]),
  Middle_Estimate = round(result_middle[, 1], 4),
  Middle_SE       = round(result_middle[, 2], 4),
  Middle_p        = signif(result_middle[, 4], 4),
  Middle_Sig      = sao_sig(result_middle[, 4]),
  stringsAsFactors = FALSE
)

dir.create(dir_tables, recursive = TRUE, showWarnings = FALSE)
dir.create(dir_handoff, recursive = TRUE, showWarnings = FALSE)
writeLines(c(header, "", table_text),
  file.path(dir_tables, "Bang_4.3_TWFE_Phan_nhom.txt"), useBytes = TRUE)
ghi_csv_chuan(bang_43_df, file.path(dir_tables, "Bang_4.3_TWFE_Phan_nhom.csv"))
xuat_excel_chuan(bang_43_df, file.path(dir_tables, "Bang_4.3_TWFE_Phan_nhom.xlsx"), "TWFE_PhanNhom")
save(data_model_df, formula_model, tinh_cluster_se,
  model_twfe, model_twfe_low, model_twfe_middle,
  cov_cluster_twfe, cov_cluster_low, cov_cluster_middle,
  result_twfe, result_low, result_middle, bang_43_df, run_metadata,
  file = file.path(dir_handoff, "C_ban_giao_TWFE_subsample.RData"), compress = "xz")
cat("Đã xuất TXT, CSV (dấu phẩy UTF-8 BOM), XLSX tại:", normalizePath(dir_tables), "\n")
cat("Đã xuất RData bàn giao tại:", normalizePath(dir_handoff), "\n")
print(data.frame(model = names(models), observations = observations, countries = clusters))
