# Phân Tích Các Yếu Tố Kinh Tế Vĩ Mô Liên Quan Đến Tỷ Lệ Thất Nghiệp Tại Các Quốc Gia Thu Nhập Thấp Và Trung Bình (LMICs)

![World Bank WDI & ILO](https://img.shields.io/badge/Data-World%20Bank%20WDI%20%26%20ILO-1D4ED8?style=flat-square)

**Tiếp cận từ thực nghiệm tương quan và định hướng suy luận nhân quả (2015–2025)**

---

## 1. Thông tin chung về đề tài

- **Tên đề tài:** *Phân tích các yếu tố kinh tế vĩ mô liên quan đến tỷ lệ thất nghiệp tại các quốc gia thu nhập thấp và trung bình: Tiếp cận từ thực nghiệm tương quan và định hướng suy luận nhân quả.*
- **Đơn vị thực hiện:** Khoa Toán Thống kê — Trường Đại học Tôn Đức Thắng (TDTU), Lớp `250C0301`.
- **Giảng viên hướng dẫn (GVHD):** Thầy Phó Kim Hùng.
- **Nhóm nghiên cứu & Phân công vai trò:**
  - **Nguyễn Phi Hùng** — Thiết kế kiến trúc kinh tế lượng, mô hình cơ sở (OLS/REM/FEM/Cluster-SE), bộ 5 kiểm định chẩn đoán, và toàn bộ hệ thống kiểm định bền vững (Robustness Checks, Pesaran CD, Driscoll–Kraay).
  - **Cao Hoàng Dũng** — Mô hình hiệu ứng cố định 2 chiều (TWFE), phân nhóm thu nhập (`Low` vs `Middle`), đối chiếu FEM–TWFE, kiểm định độ nhạy nhóm `Low` & tương tác, chuỗi hiệu ứng năm.
  - **Lê Thị Kim Chi** — Xử lý & lọc dữ liệu WDI, kiểm kê độ bao phủ (`coverage_table`), thống kê mô tả, phân tích khám phá (EDA), ma trận tương quan & đa cộng tuyến (VIF).

---

## 2. Dữ liệu & Phạm vi mẫu

- **Nguồn dữ liệu:** World Bank World Development Indicators (WDI) / ILO (*Modeled ILO Estimate*), giai đoạn **`2015–2025`** (tải thêm năm đệm **`2014`** để tính biến trễ $t-1$).
- **Quy mô quốc gia:** **`89` quốc gia thu nhập thấp và trung bình (LMICs)**:
  - **Low income:** `13` quốc gia (*100% thuộc khu vực Sub-Saharan Africa*).
  - **Lower-middle income:** `37` quốc gia.
  - **Upper-middle income:** `39` quốc gia (*khi gộp chung với Lower-middle thành `76` nước nhóm Middle*).
- **Các tệp dữ liệu khóa sổ (`01_Data/`):**
  - `panel_clean_final.*` (**`N = 921` dòng**, `89` quốc gia, `T = 8–11` năm, cấp độ năm $t$, dùng `NY.GDP.PCAP.KD` theo giá thực cố định): Dùng cho **Thống kê mô tả (`Bảng 4.1`) & EDA**.
    - Tỷ lệ thất nghiệp trung bình toàn mẫu: **`7.783%`** (`SD = 6.299`, `Min = 0.119%`, `Max = 34.007%`).
    - Theo phân tầng thu nhập: `Low = 4.883%` (`N = 129`), `Lower-middle = 7.926%` (`N = 380`), `Upper-middle = 8.560%` (`N = 412`).
  - `data_model_df.*` (**`N = 916` dòng**, `89` quốc gia, `T = 7–11` năm, dùng biến giải thích trễ $t-1$ và `NY.GDP.PCAP.CD`): Khóa làm **mẫu hồi quy cơ sở (`Bảng 4.2`–`4.5`, `4.7`)**.
  - Tập đối chứng **chuẩn năm lịch (`N = 915`)**: Loại 1 quan sát `GMB 2017` bị trượt biến trễ do khuyết năm `2016`; tập đối chứng đổi sang **`.KD` (`N = 832`)** trong `Bảng 4.6`.

---

## 3. Cấu trúc thư mục chuẩn & Ánh xạ đầu ra

Kho lưu trữ tuân theo cây chuẩn `NCKH_LMICs_Unemployment/`:

```text
lmics-unemployment-econometrics/
├── 01_Data/                         # Dữ liệu khóa sổ từ GĐ1–GĐ2 (8 tệp .csv/.xlsx/.RData)
├── 02_Scripts/                      # Toàn bộ mã nguồn R từ GĐ1 đến GĐ3 (10 tệp .R)
├── 03_Outputs/
│   ├── Tables/                      # 22 tệp bảng số liệu (Bảng 4.1–4.7, 5 kiểm định, VIF)
│   ├── Figures/                     # 11 tệp biểu đồ 300 dpi + dữ liệu Hình 4.8 (đã hiệu chỉnh 28/11)
│   ├── output_heatmap/              # 12 tệp ma trận tương quan Pearson/Spearman/Within & VIF
│   └── Handoff_RData/               # 4 tệp .RData bàn giao nội bộ giữa các thành viên (B, C, D, Dung_GD3)
└── 04_Docs/
    ├── GĐ2/                         # Kế hoạch, thu hoạch & giải trình GĐ2 (5 tệp .docx)
    ├── GĐ3/                         # Kế hoạch, biên bản họp, bản thảo 5 chương & thu hoạch GĐ3 (9 tệp)
    └── GĐ4/                         # Kế hoạch nâng cấp GĐ4A–GĐ4B (hướng Tạp chí Q1–Q2) (4 tệp)
```

### Bảng ánh xạ Bảng & Hình trong báo cáo

| Thứ tự trên báo cáo | Tệp đầu ra tương ứng trong `03_Outputs/` | Nguồn script (`02_Scripts/`) |
| :--- | :--- | :--- |
| **Bảng 4.1** | `Tables/Bang_4.1_Thong_ke_mo_ta.csv` (`.xlsx`) | Thống kê mô tả `N = 921` (Kim Chi) |
| **Bảng 4.2** | `Tables/Bang_4.2_Baseline_stargazer.txt` (`.html`) & `Bang_4.2_So_sanh_FEM_Standard_vs_Cluster.csv` | `02_Hung_MoHinh_Baseline.R` |
| **Bảng 4.3** | `Tables/Bang_Tom_tat_5_kiem_dinh.csv` (`.xlsx`) | `02_Hung_MoHinh_Baseline.R` |
| **Bảng 4.4** | `Tables/Bang_4.4_Doi_chieu_FEM_vs_TWFE.txt` (`.csv`) & `Bang_4.4_Thong_tin_mo_hinh.csv` | `05_Dung_GhepBang_Robustness_TWFE.R` |
| **Bảng 4.5** | `Tables/Bang_4.3_TWFE_Phan_nhom.txt` | `03_Dung_MoHinh_TWFE_PhanNhom.R` |
| **Bảng 4.6** | `Tables/Bang_4.6_Robustness_Checks.txt` (`.csv/.xlsx/.html`) | `04_Hung_Robustness_Checks.R` |
| **Bảng 4.7** | `Tables/Bang_4.7_Do_nhay_Low_va_Tuong_tac.csv` (`.txt`), `Bang_4.7_Do_nhay_Low_chi_tiet.csv`, `Bang_4.7_Kiem_dinh_tuong_tac.csv` | `05_Dung_GhepBang_Robustness_TWFE.R` |
| **Hình 4.1 – 4.3** | `Figures/Hinh_4.1_Xu_huong_that_nghiep.png`, `Hinh_4.2_Phan_tan_Okun.png`, `Hinh_4.3_Phan_tan_Phillips.png` | `01_Chi_EDA_ThongKeMoTa.R` (Kim Chi) |
| **Hình 4.4** | `Figures/Hinh_4.4_Heatmap_tuong_quan.png` | `01_Chi_EDA_ThongKeMoTa.R` / `Heatmap_tuong_quan.R` |
| **Hình 4.5 – 4.7** | `Figures/Hinh_B1_So_sanh_OLS_REM_FEM.png`, `Hinh_B2_So_sanh_FEM_Standard_vs_ClusterSE.png`, `Hinh_B3_Chan_doan_khuyet_tat_FEM.png` | `02_Hung_MoHinh_Baseline.R` |
| **Hình 4.8** | `Figures/Hinh_4.8_Hieu_ung_nam_TWFE.png` (`Hinh_4.8_Hieu_ung_nam_TWFE_data.csv`) | `05_Dung_GhepBang_Robustness_TWFE.R` |
| **Hình R1 – R2** | `Figures/Hinh_R1_Robustness_6_kich_ban.png`, `Figures/Hinh_R2_Bay_SDN2022_va_DriscollKraay.png` | `04_Hung_Robustness_Checks.R` |

> **Trạng thái tệp còn chờ bổ sung từ nhóm:** Đã bổ sung `01_Chi_EDA_ThongKeMoTa.R` và `Thu_hoach_GĐ3_KimChi.docx`; hiện chỉ còn `Thu_hoach_GĐ3_HoangDung.docx` đang chờ hoàn tất trên Drive.

---

## 4. Tóm tắt kết quả kiểm định & hồi quy chính (GĐ1–GĐ3)

### 4.1. Bộ 5 kiểm định chẩn đoán lựa chọn mô hình (`Bảng 4.3`)

| Kiểm định | Mục đích | Thống kê | `p-value` | Kết luận |
| :--- | :--- | :--- | :--- | :--- |
| **1. F-test (Chow)** | Pooled OLS vs FEM | `F = 152.3416` (`df1 = 88, df2 = 820`) | `< 2.2e-16` | Chọn **FEM** (có đặc thù riêng quốc gia) |
| **2. Breusch–Pagan LM** | Pooled OLS vs REM | $\chi^2 = 3260.0028$ (`df = 1`) | `< 2.2e-16` | REM tốt hơn Pooled OLS |
| **3. Hausman Test** | FEM vs REM | $\chi^2 = 314.7489$ (`df = 7`) | `< 2.2e-16` | Chốt **FEM** (REM bị chệch nội sinh) |
| **4. Breusch–Pagan** | Phương sai sai số thay đổi | `BP = 68.7291` (`df = 7`) | `2.668e-12` | Có khuyết tật $\to$ cần **Cluster-Robust SE** |
| **5. Breusch–Godfrey / Wooldridge** | Tự tương quan chuỗi bậc 1 | $\chi^2 = 367.5044$ (`df = 7`) | `< 2.2e-16` | Có tự tương quan $\to$ dùng **Arellano HC1 Cluster-SE** |

### 4.2. Kết quả mô hình chính & độ bền vững (`Bảng 4.2`, `4.4`–`4.7`)

- **TWFE 2 chiều Toàn mẫu (`N = 916`, `G = 89`, Cluster-Robust SE theo quốc gia):**
  - `Độ mở thương mại (t-1)` (`lag_Trade`): **`-0.0308***`** (`SE = 0.0115`) — bền vững ở mức `1%`.
  - `Log GDP bình quân đầu người (t-1)` (`lag_log_GDP_pc`): **`-2.0671**`** (`SE = 0.8447`) — bền vững ở mức `5%`.
  - `Tăng trưởng GDP (t-1)` (`lag_GDP_growth`): **`-0.0190`** (`SE = 0.0122`), không còn ý nghĩa thống kê khi kiểm soát đồng thời $\alpha_i$ và $\lambda_t$. Các biến `lag_Inflation` (`-0.0034`), `lag_FDI` (`-0.0051`), `lag_Female_LFPR` (`0.0245`), và `lag_Credit_private` (`-0.0009`) không đạt ý nghĩa ở ngưỡng `5%`.
- **Kiểm định bền vững Toàn mẫu (`Bảng 4.6`):**
  - Hai biến **`lag_Trade`** và **`lag_log_GDP_pc`** giữ vững dấu âm và ý nghĩa thống kê qua cả 5 phép thử: chuẩn hóa năm lịch (`N = 915`, bỏ `GMB 2017`), đổi sang giá cố định `.KD` (`N = 832`), Winsorize lạm phát 1–99% (`[-1.4940%, 50.4914%]`), và bỏ giai đoạn COVID `2020–2021` kèm lọc siêu lạm phát `SDN 2022` (`N = 737`).
  - **Phụ thuộc chéo (Pesaran CD):** Giảm **`87.1%`** khi bổ sung hiệu ứng cố định năm (từ `CD = 24.3238, p = 1.10e-130` ở FEM xuống `CD = 3.1258, p = 0.0018` ở TWFE). Cột `Driscoll–Kraay (vcovSCC)` chỉ mang tính tham khảo do $T = 11 \ll N = 89$ làm sai số chuẩn bị chệch giảm.
- **Độ nhạy nhóm thu nhập thấp `Low` (`G = 13, df = 12`) & Tương tác `Low - Middle` (`Bảng 4.7`):**
  - Trong nhóm `Low` (`N = 128`), khi Winsorize ngưỡng `q99 = 50.4914`, sai số chuẩn của `lag_Inflation` giãn hơn 6 lần (`0.0022` $\to$ `0.0142`), cho thấy dấu `***` ban đầu bị chi phối bởi ngoại lai siêu lạm phát Sudan (`359.09%`). Khi loại bỏ Sudan (`Low_excluding_Sudan`, `N = 120, G = 12, df = 11`), `lag_GDP_growth` mạnh lên thành **`-0.0787**`** (`p = 0.0238`).
  - Trong kiểm định tương tác `Low - Middle` (`N = 916, G = 89, df = 88`), đặc tả chính tách hiệu ứng năm theo nhóm thu nhập (`Separate year effects by income group`, khớp `100%` `Bảng 4.5`) cho thấy khác biệt cấu trúc rõ rệt nằm ở **`lag_log_GDP_pc`** (**`+3.3772***`**, `SE = 1.2606, p = 0.0088`) và **`lag_Inflation`** (**`-0.0225***`**, `SE = 0.0029, p < 0.0001`), biên ở `lag_Trade` (`+0.0263*, p = 0.0924`), còn `lag_GDP_growth` không có ý nghĩa (`-0.0439, p = 0.1616`). Đặc tả đối chiếu dùng chung hiệu ứng năm (`Common year effects`) cho `lag_log_GDP_pc = +4.1046***` (`p = 0.0004`).

> ✅ **Cập nhật kỹ thuật `Hình 4.8` (`Hinh_4.8_Hieu_ung_nam_TWFE.png`, bản chuẩn 28/11/2026):**
>
> Bản mới của `05_Dung_GhepBang_Robustness_TWFE.R` đã khắc phục triệt để lỗi dịch nhãn năm trước đây của hàm `plm::fixef(..., effect = "time", type = "dfirst")` trên bảng không cân bằng bằng cách ước lượng trực tiếp LSDV/TWFE (`lm(... + factor(iso3c) + year_factor)`, chuẩn hóa `2015 = 0`, kèm khoảng tin cậy 95% dùng `vcovCL(..., type = "HC1")`, `df = 88`). Trên biểu đồ hiện tại, năm **`2019 = -0.3207`** và cú sốc đại dịch **COVID-19** đạt đỉnh rõ rệt tại năm **`2020 = +0.5138`** (nhảy **`+0.8345`** điểm % so với `2019`, khớp chặt với đỉnh thất nghiệp thô `+0.85` điểm % ở `Hình 4.1` và phần dư FEM `+0.77` điểm % ở `Hình 4.7`).

---

## 5. Thư viện biểu đồ trực quan

### Xu hướng dữ liệu & Tương quan (EDA)
| Xu hướng thất nghiệp 2015–2025 (`Hình 4.1`) | Ma trận tương quan (`Hình 4.4`) |
| :---: | :---: |
| ![Xu hướng thất nghiệp](03_Outputs/Figures/Hinh_4.1_Xu_huong_that_nghiep.png) | ![Heatmap tương quan](03_Outputs/Figures/Hinh_4.4_Heatmap_tuong_quan.png) |

### Mô hình cơ sở & Chẩn đoán khuyết tật (GĐ2)
| So sánh OLS / REM / FEM (`Hình 4.5 / B1`) | FEM Standard SE vs Cluster-SE (`Hình 4.6 / B2`) |
| :---: | :---: |
| ![So sánh OLS REM FEM](03_Outputs/Figures/Hinh_B1_So_sanh_OLS_REM_FEM.png) | ![FEM Standard vs Cluster SE](03_Outputs/Figures/Hinh_B2_So_sanh_FEM_Standard_vs_ClusterSE.png) |

| Chẩn đoán phần dư & Cú sốc COVID-19 (`Hình 4.7 / B3`) | Chuỗi hiệu ứng năm TWFE kèm KTC 95% (`Hình 4.8`) |
| :---: | :---: |
| ![Chẩn đoán khuyết tật FEM](03_Outputs/Figures/Hinh_B3_Chan_doan_khuyet_tat_FEM.png) | ![Hiệu ứng năm TWFE](03_Outputs/Figures/Hinh_4.8_Hieu_ung_nam_TWFE.png) |

### Kiểm định độ bền vững (GĐ3)
| 6 kịch bản Robustness (`Hình R1`) | Bẫy SDN 2022 & Cảnh báo Driscoll–Kraay (`Hình R2`) |
| :---: | :---: |
| ![Robustness 6 kịch bản](03_Outputs/Figures/Hinh_R1_Robustness_6_kich_ban.png) | ![Bẫy SDN 2022 và Driscoll Kraay](03_Outputs/Figures/Hinh_R2_Bay_SDN2022_va_DriscollKraay.png) |

---

## 6. Hướng dẫn tái lập kết quả (Replication) & Lộ trình GĐ4

### Yêu cầu môi trường R
Cài đặt R ($\ge 4.3$) và các gói:
```r
install.packages(c("plm", "lmtest", "sandwich", "stargazer", "dplyr", "ggplot2", "openxlsx", "car", "corrplot"))
```

### Thứ tự thực thi mã nguồn
Từ thư mục gốc của dự án (chú ý cấu hình đường dẫn làm việc khớp với cấu trúc `01_Data/`, `02_Scripts/`, `03_Outputs/`):
1. `02_Scripts/00_TienIch_XuatExcel.R` — Tiện ích xuất bảng `.csv`/`.xlsx`.
2. `02_Scripts/01_Chi_EDA_ThongKeMoTa.R` & `Heatmap_tuong_quan.R` — Thống kê mô tả (`Bảng 4.1`), biểu đồ EDA (`Hình 4.1–4.4`), ma trận tương quan và kiểm tra đa cộng tuyến `VIF`.
3. `02_Scripts/02_Hung_MoHinh_Baseline.R` — Ước lượng OLS/REM/FEM, Cluster-SE, 5 kiểm định (`Bảng 4.2`, `4.3`, `Hinh_B1`–`B3`, `B_ban_giao`).
4. `02_Scripts/03_Dung_MoHinh_TWFE_PhanNhom.R` — TWFE Toàn mẫu & `Low`/`Middle` (`Bảng 4.5`, `C_ban_giao`).
5. `02_Scripts/04_Hung_Robustness_Checks.R` — 5 phép thử Robustness Toàn mẫu (`Bảng 4.6`, `Hinh_R1`, `Hinh_R2`, `D_ban_giao`).
6. `02_Scripts/05_Dung_GhepBang_Robustness_TWFE.R` — Ghép `Bảng 4.4`, `Bảng 4.7` (độ nhạy `Low` & tương tác) và xuất `Hinh_4.8` kèm `Dung_GD3_outputs.RData`.

### Lộ trình phát triển Giai đoạn 4 (12/2026 – 05/2027)
Chi tiết kế hoạch nâng cấp xem tại [04_Docs/GĐ4/Ke_Hoach_GD4_Chi_Tiet.md](04_Docs/GĐ4/Ke_Hoach_GD4_Chi_Tiet.md):
- **GĐ4A (Chuẩn nghiệm thu xuất sắc NCKHSV TDTU):** Kiểm định nghiệm đơn vị thế hệ 2 (*Pesaran CIPS*), Wild Cluster Bootstrap cho nhóm nhỏ (`G = 13`), Balanced sub-panel `2015–2024`, phân tích độ nhạy biến ẩn (`sensemakr`), kiểm chứng cơ chế phi chính thức/thanh niên (`SL.EMP.VULN.ZS`, `SL.UEM.1524.ZS`), `Region × Year FE`, Okun bất đối xứng và Local Projections IRF.
- **GĐ4B (Chuẩn xuất bản quốc tế):** Two-step System GMM (*Blundell–Bond 1998*, hiệu chỉnh *Windmeijer*), *Pesaran CCEP* xử lý triệt để phụ thuộc chéo, hoàn thiện bài báo IMRaD và gói tái lập `run_all.R`.
