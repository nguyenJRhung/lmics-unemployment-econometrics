ds_goi = c("dplyr", "ggplot2", "corrplot")
for (goi in ds_goi) {
  if (!require(goi, character.only = TRUE)) {
    install.packages(goi)
    library(goi, character.only = TRUE)
  }
}

if (file.exists("01_Data/panel_clean_final.RData")) {
  load("01_Data/panel_clean_final.RData")
} else if (file.exists("panel_clean_final.RData")) {
  load("panel_clean_final.RData")
} else {
  cat("Không thấy file trong thư mục hiện tại. Hãy chọn file panel_clean_final.RData...\n")
  load(file.choose())
}
panel_clean_final = as.data.frame(panel_clean_final)

thu_muc_bang = "03_Outputs/Tables"
thu_muc_hinh = "03_Outputs/Figures"
dir.create(thu_muc_bang, recursive = TRUE, showWarnings = FALSE)
dir.create(thu_muc_hinh, recursive = TRUE, showWarnings = FALSE)

bien_nghien_cuu = c("Unemployment", "GDP_growth", "ln_GDP_pc", "Inflation",
                    "FDI", "Trade", "Female_LFPR", "Credit_private")

bien_giai_thich = setdiff(bien_nghien_cuu, "Unemployment")

nhom_thu_nhap = c("Low income", "Lower middle income", "Upper middle income")
panel_clean_final$income = factor(panel_clean_final$income, levels = nhom_thu_nhap)

cat("Số dòng quan sát        :", nrow(panel_clean_final), "(kỳ vọng: 921)\n")
cat("Số quốc gia             :", n_distinct(panel_clean_final$iso3c), "\n")
cat("Số ô bị khuyết (NA)     :", sum(is.na(panel_clean_final[, bien_nghien_cuu])), "(kỳ vọng: 0)\n")
cat("Số quốc gia theo nhóm thu nhập:\n")
print(panel_clean_final %>% distinct(iso3c, income) %>% count(income))
if (nrow(panel_clean_final) != 921) {
  warning("Số dòng khác 921! Hãy kiểm tra lại bạn có đang mở đúng file panel_clean_final.RData không.")
}

giao_dien = theme_minimal(base_size = 13) +
  theme(
    plot.title      = element_text(face = "bold", size = 15),
    plot.subtitle   = element_text(color = "grey30", size = 11),
    plot.caption    = element_text(color = "grey40", size = 9, hjust = 0),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )
mau_nhom = c("Low income"           = "#E69F00",
             "Lower middle income"  = "#0072B2",
             "Upper middle income"  = "#009E73")

tinh_5_chi_so = function(x, ten_bien, ten_nhom) {
  data.frame(
    Bien_so = ten_bien,
    Nhom    = ten_nhom,
    N       = sum(!is.na(x)),
    Mean    = round(mean(x, na.rm = TRUE), 3),
    SD      = round(sd(x, na.rm = TRUE), 3),
    Min     = round(min(x, na.rm = TRUE), 3),
    Max     = round(max(x, na.rm = TRUE), 3),
    stringsAsFactors = FALSE
  )
}

tinh_cho_1_nhom = function(du_lieu, ten_nhom) {
  ket_qua = lapply(bien_nghien_cuu, function(b) tinh_5_chi_so(du_lieu[[b]], b, ten_nhom))
  do.call(rbind, ket_qua)
}

so_nuoc_toan_mau = n_distinct(panel_clean_final$iso3c)
bang_4_1 = tinh_cho_1_nhom(panel_clean_final,
                           paste0("Toan mau (", so_nuoc_toan_mau, " nuoc)"))

for (nhom in nhom_thu_nhap) {
  du_lieu_nhom = panel_clean_final[panel_clean_final$income == nhom, ]
  so_nuoc      = n_distinct(du_lieu_nhom$iso3c)
  bang_4_1     = rbind(bang_4_1,
                       tinh_cho_1_nhom(du_lieu_nhom, paste0(nhom, " (", so_nuoc, " nuoc)")))
}
rownames(bang_4_1) = NULL

print(bang_4_1, row.names = FALSE)

if (file.exists("02_Scripts/00_TienIch_XuatExcel.R")) {
  source("02_Scripts/00_TienIch_XuatExcel.R", encoding = "UTF-8")
} else if (file.exists("00_TienIch_XuatExcel.R")) {
  source("00_TienIch_XuatExcel.R", encoding = "UTF-8")
}
if (exists("ghi_csv_chuan")) {
  ghi_csv_chuan(bang_4_1, file.path(thu_muc_bang, "Bang_4.1_Thong_ke_mo_ta.csv"), row_names = FALSE)
} else {
  write.csv(bang_4_1, file.path(thu_muc_bang, "Bang_4.1_Thong_ke_mo_ta.csv"), row.names = FALSE, fileEncoding = "UTF-8")
}
getwd()


if (interactive()) View(bang_4_1, title = "Bang 4.1")

xu_huong = panel_clean_final %>%
  group_by(year) %>%
  summarise(TB_that_nghiep = mean(Unemployment),
            So_nuoc        = n(),
            .groups        = "drop")
print(as.data.frame(xu_huong), row.names = FALSE)

y_max = max(xu_huong$TB_that_nghiep)
y_min = min(xu_huong$TB_that_nghiep)
diem_2020 = xu_huong[xu_huong$year == 2020, ]

bd_duong = ggplot(xu_huong, aes(x = year, y = TB_that_nghiep)) +
  annotate("rect", xmin = 2019.6, xmax = 2020.4, ymin = -Inf, ymax = Inf,
           fill = "#C0392B", alpha = 0.12) +
  geom_line(color = "#1F4E79", linewidth = 1.1) +
  geom_point(color = "#1F4E79", size = 2.8) +
  geom_point(data = diem_2020, color = "#C0392B", size = 6) +
  geom_text(aes(label = sprintf("%.2f", TB_that_nghiep)),
            vjust = -1.2, size = 3.6, color = "grey20") +
  annotate("label", x = 2020, y = y_max + 0.72,
           label = "Năm 2020: cú sốc COVID-19",
           fill = "#C0392B", color = "white", fontface = "bold", size = 4) +
  scale_x_continuous(breaks = 2015:2025) +
  coord_cartesian(ylim = c(y_min - 0.5, y_max + 1.05)) +
  labs(
    title    = "Tỷ lệ thất nghiệp trung bình tại các nước thu nhập thấp và trung bình, 2015-2025",
    subtitle = "Trung bình của tất cả các nước có số liệu trong năm đó",
    x        = "Năm",
    y        = "Tỷ lệ thất nghiệp trung bình (% lực lượng lao động)",
    caption  = paste0("Nguồn: WDI (ước lượng ILO), tính toán của nhóm. Số nước mỗi năm từ ",
                      min(xu_huong$So_nuoc), " đến ", max(xu_huong$So_nuoc),
                      " (các năm cuối thiếu số liệu của một số nước).")
  ) +
  giao_dien

print(bd_duong) 
ggsave(file.path(thu_muc_hinh, "Hinh_4.1_Xu_huong_that_nghiep.png"), plot = bd_duong,
       width = 10, height = 6, dpi = 300, bg = "white")

ve_phan_tan = function(du_lieu, bien_x, ten_x, tieu_de, phu_de, gioi_han_x = NULL, ghi_chu = "") {
  mo_hinh = lm(reformulate(bien_x, response = "Unemployment"), data = du_lieu)
  he_so   = coef(mo_hinh)[2]                          # độ dốc của đường thẳng
  r       = cor(du_lieu[[bien_x]], du_lieu$Unemployment)
  p_gt    = summary(mo_hinh)$coefficients[2, 4]       # p-value của độ dốc
  p_chu   = ifelse(p_gt < 0.001, "p < 0.001", paste0("p = ", sprintf("%.3f", p_gt)))
  chu_thich = paste0("Độ dốc = ", sprintf("%.3f", he_so), "\n",
                     "r = ", sprintf("%.3f", r), "  (", p_chu, ")\n",
                     "R² = ", sprintf("%.3f", summary(mo_hinh)$r.squared))

  ggplot(du_lieu, aes(x = .data[[bien_x]], y = Unemployment)) +
    geom_point(aes(color = income), alpha = 0.55, size = 2) +
    geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
                color = "black", fill = "grey60", linewidth = 1.1) +
    annotate("label", x = -Inf, y = Inf, label = chu_thich, hjust = -0.08, vjust = 1.2,
             size = 4, fill = "white", color = "black") +
    scale_color_manual(values = mau_nhom, name = "Nhóm thu nhập") +
    coord_cartesian(xlim = gioi_han_x) +
    labs(title = tieu_de, subtitle = phu_de, x = ten_x,
         y = "Tỷ lệ thất nghiệp (% lực lượng lao động)",
         caption = ghi_chu) +
    giao_dien
}
bd_okun = ve_phan_tan(
  panel_clean_final, "GDP_growth", "Tốc độ tăng trưởng GDP thực (%/năm)",
  "Đồ thị Okun: Tăng trưởng kinh tế và thất nghiệp",
  "Mỗi chấm là 1 quốc gia trong 1 năm (921 quan sát); đường đen là đường hồi quy tuyến tính."
)
print(bd_okun)
ggsave(file.path(thu_muc_hinh, "Hinh_4.2_Phan_tan_Okun.png"), plot = bd_okun, width = 10, height = 6, dpi = 300, bg = "white")
cat(">>> Đã lưu: Hinh_4.2_Phan_tan_Okun.png\n")

gioi_han_lam_phat = c(-5, 30)
so_diem_ngoai = sum(panel_clean_final$Inflation > 30 | panel_clean_final$Inflation < -5)

bd_phillips = ve_phan_tan(
  panel_clean_final, "Inflation", "Tỷ lệ lạm phát CPI (%/năm)",
  "Đồ thị Phillips: Lạm phát và thất nghiệp",
  "Mỗi chấm là 1 quốc gia trong 1 năm (921 quan sát); đường đen là đường hồi quy tuyến tính",
  gioi_han_x = gioi_han_lam_phat,
  ghi_chu = paste0("Nguồn: WDI, tính toán của nhóm. Khung nhìn thu phóng từ -5% đến 30%; ",
                   so_diem_ngoai, " điểm lạm phát cực lớn nằm ngoài khung nhưng vẫn được tính vào đường hồi quy.")
)
print(bd_phillips)
ggsave(file.path(thu_muc_hinh, "Hinh_4.3_Phan_tan_Phillips.png"), plot = bd_phillips, width = 10, height = 6, dpi = 300, bg = "white")
cat(">>> Đã lưu: Hinh_4.3_Phan_tan_Phillips.png\n")

for (b in c("GDP_growth", "Inflation")) {
  m = lm(reformulate(b, response = "Unemployment"), data = panel_clean_final)
  cat(sprintf("%-11s: độ dốc = %7.3f | r = %6.3f | p-value = %.4f\n",
              b, coef(m)[2], cor(panel_clean_final[[b]], panel_clean_final$Unemployment),
              summary(m)$coefficients[2, 4]))
}
ma_tran = cor(panel_clean_final[, bien_giai_thich], use = "complete.obs")
print(round(ma_tran, 3))

ve_heatmap = function() {
  corrplot(ma_tran,
           method      = "color",
           type        = "upper",
           diag        = FALSE,
           addCoef.col = "black",
           number.cex  = 0.95,
           tl.col      = "black",
           tl.srt      = 45,
           tl.cex      = 0.95,
           col         = colorRampPalette(c("#2166AC", "white", "#B2182B"))(200),
           cl.cex      = 0.85,
           mar         = c(0, 0, 3, 0),
           title       = "Ma trận tương quan giữa 7 biến giải thích (921 quan sát)")
}

ve_heatmap()   # <-- hiện heatmap ở khung Plots

png(file.path(thu_muc_hinh, "Hinh_4.4_Heatmap_tuong_quan.png"), width = 8, height = 7.5, units = "in", res = 300)
ve_heatmap()
dev.off()
cat(">>> Đã lưu: Hinh_4.4_Heatmap_tuong_quan.png\n")

cac_cap = t(combn(bien_giai_thich, 2))
bang_cap = data.frame(
  Bien_1 = cac_cap[, 1],
  Bien_2 = cac_cap[, 2],
  r      = round(ma_tran[cbind(cac_cap[, 1], cac_cap[, 2])], 3),
  stringsAsFactors = FALSE
)
bang_cap$Abs_r = abs(bang_cap$r)
bang_cap$Muc_do = as.character(cut(bang_cap$Abs_r,
                                   breaks = c(-Inf, 0.3, 0.5, 0.8, Inf),
                                   labels = c("Yeu (<0.3)", "Vua (0.3-0.5)",
                                              "Kha manh (0.5-0.8)", "RAT CAO (>0.8)"),
                                   right  = FALSE))
bang_cap = bang_cap[order(-bang_cap$Abs_r), ]
rownames(bang_cap) = NULL

print(bang_cap, row.names = FALSE)
vif = sapply(bien_giai_thich, function(b) {
  cac_bien_con_lai = setdiff(bien_giai_thich, b)
  r2 = summary(lm(reformulate(cac_bien_con_lai, response = b), data = panel_clean_final))$r.squared
  1 / (1 - r2)
})
bang_vif = data.frame(Bien = names(vif), VIF = round(as.numeric(vif), 2))
bang_vif$Danh_gia = ifelse(bang_vif$VIF < 5, "An toàn",
                           ifelse(bang_vif$VIF < 10, "Cần theo dõi", "Nghiêm trọng"))
cat("\n--- Chỉ số VIF của 7 biến giải thích ---\n")
print(bang_vif, row.names = FALSE)

tq_that_nghiep = data.frame(
  Bien_so = bien_giai_thich,
  r_voi_Unemployment = round(sapply(bien_giai_thich,
                                    function(b) cor(panel_clean_final[[b]], panel_clean_final$Unemployment)), 3)
)
cat("\n--- Tương quan của từng biến với Thất nghiệp ---\n")
print(tq_that_nghiep, row.names = FALSE)


write.csv2(round(ma_tran, 3), file.path(thu_muc_bang, "Ma_tran_tuong_quan.csv"), row.names = TRUE)
write.csv2(bang_cap,          file.path(thu_muc_bang, "Cap_bien_tuong_quan.csv"), row.names = FALSE)
write.csv2(bang_vif,          file.path(thu_muc_bang, "VIF_canh_bao.csv"),        row.names = FALSE)

cap_max = bang_cap[1, ]
cap_min = bang_cap[nrow(bang_cap), ]
cat("Cặp |r| LỚN NHẤT :", cap_max$Bien_1, "&", cap_max$Bien_2, "-> r =", cap_max$r, "\n")
cat("Cặp |r| NHỎ NHẤT :", cap_min$Bien_1, "&", cap_min$Bien_2, "-> r =", cap_min$r, "\n")
cap_vuot = bang_cap[bang_cap$Abs_r > 0.8, ]
if (nrow(cap_vuot) == 0) {
  cat("Số cặp vượt ngưỡng |r| > 0.8 : 0\n")
} else {
  cat("Số cặp vượt ngưỡng |r| > 0.8 :", nrow(cap_vuot), "\n")
  print(cap_vuot, row.names = FALSE)
}
cat("VIF lớn nhất:", max(bang_vif$VIF), "(", bang_vif$Bien[which.max(bang_vif$VIF)], ")\n")
cat("   ", getwd(), "\n")
cat("======================================================\n")
cat("\nBảng (csv2) :\n"); print(list.files(thu_muc_bang))
cat("\nHình (png)  :\n"); print(list.files(thu_muc_hinh))
