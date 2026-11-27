# KẾ HOẠCH CHI TIẾT GIAI ĐOẠN 4 & CHIẾN LƯỢC NÂNG TẦM CÔNG TRÌNH NCKH
## Mục tiêu kép: Đạt ≥ 9.5/10 Nghiệm thu NCKHSV (TDTU) & Đủ chuẩn Đăng Tạp chí Quốc tế Uy tín (Scopus Q1–Q2 / SSCI)

- **Đề tài:** *Phân tích các yếu tố kinh tế vĩ mô liên quan đến tỷ lệ thất nghiệp tại các quốc gia thu nhập thấp và trung bình (LMICs): Tiếp cận từ thực nghiệm tương quan và định hướng suy luận nhân quả*
- **Đơn vị:** Khoa Toán Thống kê — Trường Đại học Tôn Đức Thắng (Lớp `250C0301`)
- **Giảng viên hướng dẫn (GVHD):** Thầy Phó Kim Hùng
- **Nhóm thực hiện:** Lê Thị Kim Chi (`C2500161`), Nguyễn Phi Hùng (`C2500174`), Cao Hoàng Dũng (`C2500165`)
- **Thời điểm lập kế hoạch:** 25/11/2026 *(Chuẩn bị trước cho giai đoạn ngay sau cuộc họp nghiệm thu GĐ3 ngày 27/11/2026)*

---

## 1. BỐI CẢNH THỰC TẾ & 07 TIÊU CHÍ CỐT LÕI CỦA KẾ HOẠCH GĐ4

### 1.1. Chẩn đoán thực trạng dự án (tính đến 25/11/2026)

Từ đối chiếu hồ sơ đăng ký ([BM01](../../H%E1%BB%93%20s%C6%A1/BM01.+Phieudangkydetai_ThayKimHung.pdf), [BM02](../../H%E1%BB%93%20s%C6%A1/BM02.+De+cuong+nghien+cuu_ThayPhoKimHung.docx)), kế hoạch GĐ3 ([MotaGĐ3.docx](../../G%C4%903/Detail/MotaG%C4%903.docx)), luồng bàn giao ([Sơ đồ làm việc nhóm.txt](../../G%C4%903/Detail/S%C6%A1%20%C4%91%E1%BB%93%20l%C3%A0m%20vi%E1%BB%87c%20nh%C3%B3m.txt)) và kết quả thực nghiệm thực tế trên R (`Bang_4.1`–`Bang_4.6`, `Bang_Tom_tat_5_kiem_dinh.csv`), nhóm đang nắm vị thế thuận lợi nhưng cũng đối mặt với những điểm nhạy cảm rõ rệt:

| Khía cạnh | Thực trạng ghi nhận ngày 25/11/2026 | Hệ quả đối với thiết kế GĐ4 |
| :--- | :--- | :--- |
| **Tiến độ so với Đề cương BM02** | Nhóm dự kiến nghiệm thu GĐ3 vào **27/11/2026**, vượt tiến độ **4–5 tháng** so với lịch BM02 (Nghiệm thu cấp Khoa: cuối **05/2027**; cấp Trường: **07/2027**). | Nhóm sở hữu **"khoảng thời gian vàng" (12/2026 – 04/2027)** để vừa hoàn thiện báo cáo NCKHSV xuất sắc ≥ 9.5/10, vừa nâng cấp kinh tế lượng đủ chuẩn nộp Tạp chí Quốc tế. |
| **Nhịp độ nhân sự thực tế** | **Nguyễn Phi Hùng (`C2500174`):** Hoàn thành sớm 100% GĐ3 (`04_Hung_Robustness_Checks.R`, `Bang_4.6`, `D_ban_giao`, `Thu_hoach_GĐ3`).<br>**Cao Hoàng Dũng (`C2500165`):** Chắc tay TWFE, phân nhóm, ghép nối hệ thống & Chương 5; đang chốt `05_Dung_GhepBang_Robustness_TWFE.R` và `Draft v1` (25–26/11).<br>**Lê Thị Kim Chi (`C2500161`):** Phụ trách EDA, dữ liệu WDI & Chương 1–2; vừa khắc phục xong sự cố máy tính cuối GĐ2/đầu GĐ3 (`01_Chi_EDA_ThongKeMoTa.R`, `Hinh_4.1–4.3`, Phụ lục A). | GĐ4 bắt buộc **tách luồng song song không nghẽn cổ chai**: không đẩy khâu lập trình R nặng sang Chi làm nút cổ chai; giao Hùng và Dũng gánh lõi kinh tế lượng nâng cao (`07`–`09`), còn Chi phụ trách dữ liệu cơ chế đồng nguồn WDI (`06`), khung lý thuyết quốc tế, đối chiếu văn bản & trực quan hóa. |
| **Ràng buộc học vụ** | Cả 3 thành viên là sinh viên khóa 25 (`C25...`), sắp bước vào **cao điểm ôn & thi cuối kỳ HK1 (cuối 12/2026 – 01/2027)** và **nghỉ Tết Nguyên Đán (02/2027)**. | Không dồn deadline vào tuần thi & Tết; chia GĐ4 thành **GĐ4A** (chốt báo cáo NCKHSV trình GVHD trước **20/12/2026**) và **GĐ4B** (chỉnh sửa GVHD, chạy System GMM + CCEP chuẩn Quốc tế & luyện Slide từ **01–05/2027**). |
| **Rủi ro dữ liệu & phiên bản cũ** | Bộ dữ liệu khóa sổ thực tế có **89 quốc gia** (`13 Low` — 100% thuộc Sub-Saharan Africa; `37 Lower-Middle`; `39 Upper-Middle`, gộp `76 Middle`), $N=921$ (EDA `.KD`), $N=916$ (gốc `.CD`), $N=915$ (chuẩn lịch bỏ `GMB 2017`), năm 2025 tụt còn **51 nước** (`2023: 84; 2024: 79; 2025: 51`). **Cảnh báo:** Thư mục cũ `Project Antigravity\Scienctific-Research-Project` vẫn chứa bản thảo nháp lỗi thời (`88 nước`, `N=968`, Okun `-0.0584**`, Phillips `-0.0214***`, thêm biến chi tiêu chính phủ/vốn con người). | Phải **cô lập/lưu trữ bản thảo cũ** ngay đầu GĐ4 để tuyệt đối không ai copy nhầm số liệu sai; đồng thời xử lý trực diện nhược điểm mẫu 2025 còn 51 nước và 13/13 nước Low thuộc Sub-Saharan Africa. |
| **04 Nút thắt kết quả thực nghiệm** | (1) Tự tương quan bậc 1 cực mạnh (Wooldridge/BG $\chi^2 = 367.50, p < 2.2 \times 10^{-16}$) nhưng mô hình chính là TWFE tĩnh chưa có biến động $U_{i,t-1}$ (*Hysteresis*).<br>(2) Trên TWFE Toàn mẫu ($N=916$), **5/7 biến** (kể cả `lag_GDP_growth = -0.0190`) mất ý nghĩa thống kê, chỉ còn `lag_Trade = -0.0308***` và `lag_log_GDP_pc = -2.0671**`; giả thuyết "khu vực phi chính thức hấp thụ lao động" mới dừng ở lập luận bằng lời.<br>(3) `Pesaran CD` trên TWFE vẫn $= 3.1258$ ($p = 0.0018 < 0.01$) — phụ thuộc chéo không gian chưa khử hết.<br>(4) Chưa kiểm định tính dừng thế hệ 2 (Unit Root), chưa kiểm định Wild Cluster Bootstrap cho $G=13$ cụm nhỏ và chưa kiểm tra rơi rụng mẫu năm 2025 (51 nước). | Đây chính là **04 mục tiêu trọng tâm** mà các phương pháp bổ sung ở GĐ4 phải đánh trúng, thay vì thêm mô hình lan man. |

---

### 1.2. Hệ thống 07 Tiêu chí bắt buộc của một Kế hoạch GĐ4 thực chiến

1. **Kiến trúc Hai Đường Ray (Dual-Track Architecture):** Tách rõ **GĐ4A (Báo cáo NCKHSV ≥ 9.5/10 tuân thủ 100% BM02 + gói nâng cấp tinh gọn, trình GVHD trước 20/12/2026)** và **GĐ4B (Chuyển hóa thành Bài báo Quốc tế Scopus Q1–Q2 / SSCI + Nghiệm thu Khoa/Trường, 01–05/2027)**. Không phá vỡ bố cục 5 chương đã đăng ký BM02, nhưng mọi mã nguồn và kết quả GĐ4A đều tái sử dụng thẳng cho GĐ4B.
2. **Kỷ luật Chống Nhồi Nhét Phương Pháp (Anti-Kitchen-Sink Rule):** Tuyệt đối không đưa thêm mô hình mới chỉ vì "nghe sang". Mỗi phương pháp bổ sung bắt buộc phải giải quyết **đúng 01 đòn phản biện chết người** phát sinh từ chính Bảng 4.1–4.7 hiện tại.
3. **Bất biến Dữ liệu Khóa sổ & Mở rộng dạng Mô-đun (Data Lock & Modularity):** Giữ nguyên vẹn 100% `panel_clean_final.RData` ($N=921$) và `data_model_df.RData` ($N=916$). Các biến cơ chế tải thêm từ WDI được tách vào tập mở rộng độc lập `data_extended_mechanisms.RData` ghép trái theo khóa `(iso3c, year)` để không làm xê dịch một dấu phẩy nào của Bảng 4.1–4.7 gốc.
4. **Phân vai Độc lập — Rõ đầu mối — Cân bằng trọng số (`30% Kim Chi / 35% Phi Hùng / 35% Hoàng Dũng`):** Mọi đầu việc có người chịu trách nhiệm chính (Owner), người rà chéo (Reviewer), file đầu vào/đầu ra (`.RData`), và mốc bàn giao tách giờ tránh nghẽn cổ chai.
5. **Cổng Kiểm định Chuẩn Phản biện Quốc tế (Referee #2 Gatekeeping):** Mọi nâng cấp phải vượt qua ngưỡng thống kê nghiêm ngặt (số công cụ System GMM $< 89$, Hansen $p \in [0.10, 0.80]$, AR(2) $p > 0.10$, Pesaran CD sau CCEP $p > 0.10$, Wild Cluster Bootstrap $9.999$ lần lặp) chứ không dừng ở việc "chạy ra code".
6. **Tái lập Một Chạm (Full Reproducibility):** Toàn bộ mã nguồn GĐ4 đánh số nối tiếp `06` → `09`, tự động nhận diện thư mục tương đối, đóng gói thành **Replication Package** chuẩn quốc tế (`run_all.R`, `README.md`, `sessionInfo()`, MD5 checksum).
7. **Khớp nhịp Học vụ & Duyệt GVHD:** Chốt bản thảo trình **GVHD Thầy Phó Kim Hùng** trước kỳ thi cuối HK1 (**20/12/2026**), né tuần thi và Tết Nguyên Đán (`02/2027`), dành 03–05/2027 để hoàn thiện nhánh Quốc tế và luyện bảo vệ Hội đồng.

---

## 2. THẨM ĐỊNH KHOA HỌC Ý TƯỞNG "BỔ SUNG BIẾN GÂY NHIỄU AI & TÁCH TÁC ĐỘNG CỦA AI"

> **Kết luận thẩm định thẳng thắn:** Trực giác của bạn về AI rất nhạy bén theo dòng nghiên cứu kinh tế học lao động hiện đại (*Acemoglu & Restrepo, 2020; Cazzaniga et al. / IMF, 2024*), **NHƯNG nếu đưa trực tiếp AI làm biến gây nhiễu vào mô hình bảng 89 nước LMICs (2015–2025) hiện tại sẽ vấp phải 04 "Tử huyệt" khiến Phản biện quốc tế loại thẳng (Desk Reject) và kéo tụt điểm NCKHSV**.

### 2.1. Phân tích 04 "Tử huyệt" nếu đưa AI vào mô hình chính

1. **Tử huyệt #1 — Thiếu dữ liệu bảng 11 năm cho 89 LMICs & Bẫy triệt tiêu trong Fixed Effects:**
   - Các bộ chỉ số AI uy tín (*Stanford AI Index*, *Tortoise Global AI Index*, *OECD.AI*, *IFR Robotics*) chỉ phủ 30–60 nước phát triển/mới nổi lớn và mới có từ 2019–2020. Với **89 nước LMICs** (đặc biệt 13 nước thu nhập thấp châu Phi hạ Sahara như Burundi, Chad, Malawi, Sudan...), gần như **không tồn tại chuỗi thời gian AI 2015–2025**.
   - Bộ chỉ số có độ phủ rộng nhất là **IMF AI Preparedness Index (AIPI, 2023)** nhưng lại là **dữ liệu cắt ngang 1 năm (time-invariant)**. Nếu đưa trực tiếp $\text{AIPI}_i$ vào mô hình FEM/TWFE, nó sẽ bị **triệt tiêu hoàn toàn bởi hiệu ứng cố định quốc gia $\alpha_i$** do đa cộng tuyến hoàn hảo!
   - Nếu "chữa cháy" bằng cách lấy biến WDI như tỷ lệ dùng Internet (`IT.NET.USER.ZS`) hay xuất khẩu công nghệ cao rồi gắn nhãn là "AI" → Phản biện sẽ bắt lỗi **sai lệch đo lường nghiêm trọng (Construct Validity Failure)**: *Internet/ICT không phải là AI*.
2. **Tử huyệt #2 — Lệch pha thời gian & Cấu trúc lao động LMICs (Timing & Structural Mismatch):**
   - Mẫu nghiên cứu là `2015–2025` (thực chất tập trung mạnh ở `2015–2024`, năm 2025 mới có 51 nước). Làn sóng AI tạo sinh (Generative AI) mới thực sự lan tỏa từ cuối **2022–2023**; với độ trễ $t-1$, nó chỉ kịp tác động tối đa vào **1–2 năm cuối (`2024–2025`)**.
   - Theo nghiên cứu của **IMF (Cazzaniga et al., 2024)**, mức độ phơi nhiễm việc làm với AI tại các nước thu nhập thấp chỉ khoảng **26%** (so với **60%** ở các nước phát triển) do 50–85% lực lượng lao động LMICs nằm trong nông nghiệp và khu vực phi chính thức. Do đó, dùng AI để giải thích biến động thất nghiệp 2015–2025 trên 89 LMICs là **lệch trọng tâm thực tiễn**.
3. **Tử huyệt #3 — Bẫy "Biến kiểm soát xấu" trên Đồ thị Nhân quả (Causal DAG Trap: Bad Control / Post-Treatment Bias):**
   - Bạn dự định *"xem AI tác động lên các biến khác rồi tách tác động của AI lên các biến vĩ mô"*. Trong lý thuyết Đồ thị Nhân quả (DAG — Pearl; Angrist & Pischke; Cinelli, Forney & Pearl, 2022), cần phân biệt sinh tử hai vai trò:
     - **Vai trò 1 (AI là Confounder):** $\text{AI}_{t-1} \rightarrow X_{t-1}$ và $\text{AI}_{t-1} \rightarrow U_t$ → Cần kiểm soát AI.
     - **Vai trò 2 (AI là Mediator — rất phổ biến ở LMICs!):** Chính tăng trưởng GDP, dòng vốn FDI công nghệ cao và độ mở thương mại mới thúc đẩy doanh nghiệp nhập khẩu/ứng dụng AI ($X_{t-1} \rightarrow \text{AI}_t \rightarrow U_t$). Khi đó, **đưa AI vào phương trình hồi quy chính để "tách" sẽ phạm lỗi *Bad Control / Overcontrol Bias***, làm méo tổng tác động nhân quả của GDP/FDI/Trade lên thất nghiệp!
   - Muốn tách đúng tác động trực tiếp vs gián tiếp ($X \rightarrow \text{AI} \rightarrow U$) phải dùng **Causal Mediation Analysis (Imai et al., 2010)** với giả định *Sequential Ignorability* cực kỳ khắt khe mà dữ liệu vĩ mô đa quốc gia gần như không thể thỏa mãn.
4. **Tử huyệt #4 — Rủi ro teo mẫu & Lệch Đề cương BM02:** Đưa thêm biến ngoài WDI bị thiếu nhiều quốc gia sẽ làm mẫu co từ 89 nước xuống còn ~40–50 nước, phá hỏng mạch khóa sổ GĐ1–GĐ3 và mâu thuẫn với mục tiêu đăng ký trong BM02.

### 2.2. Giải pháp chuyển hóa ý tưởng AI thông minh & chuẩn khoa học nhất

Thay vì ép biến AI vào mô hình chính, nhóm nên xử lý mối bận tâm này theo **2 hướng chuẩn mực quốc tế**:
1. **Trong bài nghiên cứu hiện tại (Giải quyết bằng Toán–Thống kê nhân quả):**
   - Dùng **Phân tích Độ nhạy Biến gây nhiễu ẩn (`sensemakr` — Cinelli & Hazlett, 2020 / Oster, 2019 $\delta^*$)** (nằm trong **Hướng 4** bên dưới) để lượng hóa chính xác: *một cú sốc công nghệ/AI chưa quan sát được phải mạnh gấp bao nhiêu lần các biến kiểm soát hiện tại mới đủ sức làm đảo ngược tác động của `lag_Trade` và `lag_log_GDP_pc`*.
   - *(Tùy chọn phụ lục nếu vẫn muốn kiểm tra nhanh):* Chỉ dùng **IMF AIPI 2023** như một biến điều tiết bất biến theo thời gian qua số hạng tương tác $\text{Post2023}_t \times \text{AIPI}_i$ hoặc $X_{i,t-1} \times \text{AIPI}_i$ ở tiểu mục mở rộng, tuyệt đối không đưa vào mô hình chính.
2. **Tách riêng làm Bài báo số 2 (Paper 2 — 2027/2028):** Tách chủ đề *"AI Preparedness, Digitalization, and Labor Market Polarization in Developing Economies"* thành một công trình độc lập khi chuỗi dữ liệu hậu GenAI (2023–2027) đủ dài.

---

## 3. GÓC NHÌN "PHẢN BIỆN QUỐC TẾ CỰC KỲ KHÓ TÍNH" (REFEREE #2 AUDIT)

Giả sử nhóm nộp bản thảo Draft GĐ3 hiện tại tới một tạp chí **Scopus Q1/SSCI** hàng đầu (*World Development*, *Economic Modelling*, *Empirical Economics*, hoặc *Journal of Policy Modeling*). Dưới đây là **07 Tiêu chí Sinh tử** của Referee #2 và chẩn đoán thẳng tay hiện trạng của nhóm:

| # | Tiêu chí thẩm định của Referee #2 (Tạp chí Q1–Q2 / SSCI) | Hiện trạng Draft GĐ3 (/10) | Đòn phản biện "chí mạng" Referee #2 sẽ đánh vào bài của nhóm |
| :-: | :--- | :-: | :--- |
| **1** | **Nhận dạng Nhân quả & Nội sinh Động** *(Identification & Dynamic Hysteresis)* | **6.0 / 10** | *"Tiêu đề nhắc đến 'định hướng suy luận nhân quả', kiểm định Wooldridge $\chi^2 = 367.50$ chứng minh thất nghiệp có tính ì cực mạnh ($U_{i,t-1}$), vậy tại sao mô hình chính lại là **TWFE tĩnh thiếu $U_{i,t-1}$**? Bellemare et al. (2017) đã chứng minh chỉ lấy trễ $X_{i,t-1}$ KHÔNG giải quyết được nội sinh khi sai số tự tương quan! **System GMM ở đâu? Kiểm định ngoại sinh Lead Test ở đâu?**"* |
| **2** | **Chiều sâu Cơ chế Kinh tế** *(Economic Mechanism — Giải thích "Tại sao?")* | **6.5 / 10** | *"Trong TWFE, **5/7 biến (kể cả GDP growth, FDI, Credit, Inflation) đều KHÔNG có ý nghĩa thống kê**! Các tác giả giải thích bằng miệng rằng 'do khu vực phi chính thức hấp thụ lao động' và 'tăng trưởng thiên lệch vốn', nhưng **KHÔNG hề có một bảng kiểm chứng thực nghiệm nào về việc làm phi chính thức hay thất nghiệp thanh niên/giới**! Không có cơ chế, đây chỉ là tập hợp kết quả vô nghĩa thống kê (null results) thiếu thuyết phục."* |
| **3** | **Kinh tế lượng Dữ liệu bảng Thế hệ 2** *(CSD, Unit Root & Small-Cluster)* | **7.2 / 10** | *"Chính Bảng 4.6 cho thấy **Pesaran CD trên TWFE vẫn $= 3.1258$ ($p = 0.0018$)** — tức phụ thuộc chéo không gian bất đồng nhất ($\gamma_i' f_t$) CHƯA được khử sạch! Các biến `Unemployment`, `Trade`, `log_GDP_pc` đưa vào ở dạng mức nhưng **chưa có kiểm định nghiệm đơn vị Pesaran CIPS (2007)** để loại trừ hồi quy giả mạo! Nhóm Low chỉ có $G=13$ cụm nhưng **chưa có Wild Cluster Bootstrap**."* |
| **4** | **Bất đồng nhất Cấu trúc & Chống Nhiễu Địa lý** *(Heterogeneity & Nonlinearity)* | **7.0 / 10** | *"13/13 nước Low income đều nằm ở **Sub-Saharan Africa** — làm sao tách bạch hiệu ứng 'thu nhập thấp' với hiệu ứng 'khu vực Châu Phi' khi thiếu **`Region × Year FE`**? Tại sao gộp 37 Lower-Middle và 39 Upper-Middle làm một? Và tại sao không kiểm tra **tính bất đối xứng của Định luật Okun** giữa năm suy thoái ($GDP<0$) và năm tăng trưởng ($GDP>0$)?"* |
| **5** | **Độ nhạy Biến ẩn & Thiên lệch Rơi rụng cuối kỳ** *(Sensitivity & Attrition)* | **7.8 / 10** | *"Năm 2025 mẫu tụt từ 89 xuống còn **51 nước** (mất 43% mẫu) — mới chỉ cảnh báo bằng lời chứ **chưa chạy Balanced Sub-panel 2015–2024** để chứng minh không có thiên lệch chọn mẫu cuối kỳ! Đồng thời, **chưa có Oster (2019) / `sensemakr`** đo sức chịu đựng định lượng trước biến gây nhiễu ẩn."* |
| **6** | **Kỷ luật Diễn giải & Hàm ý Chính sách** *(Interpretation & Policy Rigor)* | **8.2 / 10** | *"Điểm cộng lớn là kỷ luật diễn giải tốt, không lạm ngôn nhân quả và khóa chặt nguyên tắc không khuyến nghị tăng lạm phát. Tuy nhiên, hàm ý chính sách cần gắn thẳng với **kết quả cơ chế thực nghiệm** (nhóm dễ tổn thương, thanh niên, chống sốc bất đối xứng) thay vì khuyến nghị chung chung."* |
| **7** | **Chuẩn mực Xuất bản & Tái lập** *(Writing, DAG, Visuals & Replication)* | **7.5 / 10** | *"Văn phong còn mang dáng dấp khóa luận/báo cáo SV (dài dòng ở phần giải thích OLS/FEM/REM giáo trình). Tạp chí quốc tế yêu cầu văn phong súc tích, có **Sơ đồ DAG nhận dạng**, **Biểu đồ động/độ nhạy sắc nét**, chuẩn APA 7th không lỗi, và **Replication Package** công khai chạy được 1 chạm."* |

> **Dự báo kết quả nếu giữ nguyên Draft GĐ3 (không nâng cấp GĐ4):**
> - **Nghiệm thu NCKHSV cấp Khoa TDTU:** Rất tốt, khoảng **8.8 – 9.2/10** (vượt chuẩn SV thông thường nhờ 5 kiểm định, Bảng 4.6, 4.7), **nhưng chưa chắc chạm ngưỡng 9.5–9.8/10 xuất sắc cấp Trường/giải Euréka** nếu Hội đồng Toán Thống kê chất vấn về tính dừng CIPS, $U_{i,t-1}$ (*Hysteresis*), Pesaran CD $p=0.0018$ và bằng chứng định lượng cho khu vực phi chính thức.
> - **Nộp Tạp chí Quốc tế (Scopus Q1–Q2):** Xác suất **Desk Reject / Major Revision ~85%** do 3 lỗ hổng #1, #2, #3 nêu trên.

---

# 4. ĐỀ XUẤT 05 HƯỚNG NÂNG CẤP HIỆU QUẢ NHẤT & MA TRẬN CHẤM ĐIỂM (THANG 10)

Dưới đây là **05 hướng nâng cấp có giá trị học thuật cao nhất**, không trùng lặp, thiết kế riêng cho bộ dữ liệu **89 nước LMICs ($T=11$)** của nhóm, đánh giá trên thang điểm 10 theo **3 tiêu chí**:

| Hướng | Tên phương pháp / Hướng nâng cấp | Mức độ Khó (/10) | Mức độ Quan trọng (/10) | Mức độ Tác động nâng tầm (/10) | Giải quyết Tiêu chí Referee #2 | Khuyến nghị chọn lọc (Chống nhồi nhét) |
| :---: | :--- | :-: | :-: | :-: | :--- | :--- |
| **H1** | **Kinh tế lượng Bảng Động: Two-step System GMM** *(Blundell–Bond 1998 + Windmeijer SE + Biên Bond 2002)* | **8.5** | **9.5** | **9.5** | **Tiêu chí #1** *(Hysteresis $U_{i,t-1}$ & Nội sinh hai chiều)* | **CHỌN (GĐ4B — Bắt buộc cho Tạp chí Q1–Q2)** |
| **H2** | **Kiểm chứng Cơ chế Thực nghiệm (Phi chính thức `SL.EMP.VULN.ZS`, Thanh niên `SL.UEM.1524.ZS`, Giới) + Tách 3 tầng Thu nhập + `Region × Year FE` + Okun Bất đối xứng** | **5.5** | **9.0** | **9.5** | **Tiêu chí #2 & #4** *(Chứng minh "Tại sao?", giải oan Low = 100% SSA)* | **CHỌN NGAY (GĐ4A — ROI cao nhất, đẩy điểm NCKHSV ≥ 9.5)** |
| **H3** | **Kinh tế lượng Bảng Thế hệ 2: Pesaran CIPS + `CCEP / Interactive FE`** *(diệt CD $p=0.0018$)* **+ Wild Cluster Bootstrap ($G=13$) + Balanced 2015–2024** | **7.5** | **8.5** | **8.5** | **Tiêu chí #3 & #5** *(Chặt chẽ Toán–Thống kê cho Khoa & Q1)* | **CHỌN 2 TẦNG:** *CIPS + Wild Bootstrap + Balanced ở GĐ4A; CCEP/IFE ở GĐ4B* |
| **H4** | **Hàng rào Suy luận Nhân quả hiện đại không cần IV: Lead Test ($X_{i,t+1}$) + Độ nhạy Biến ẩn (`sensemakr` / Oster $\delta^*$) + Local Projections IRF ($h=0..3$, Jordà 2005)** | **6.5** | **8.5** | **9.0** | **Tiêu chí #1 & #5** *(Thay thế hoàn hảo ý tưởng AI + động học đa kỳ)* | **CHỌN NGAY (GĐ4A — Contour Plot & IRF cực ấn tượng)** |
| **H5** | **Công cụ Ngoại sinh Bartik Shift-Share IV-2SLS cho Thương mại** *\[hoặc nhánh phụ: Tương tác `IMF AIPI 2023`\]* | **9.5** *(IV)* / **7.0** *(AIPI)* | **8.0** *(IV)* / **5.5** *(AIPI)* | **9.5 nếu $F>10$ (rủi ro cao)** / **6.5** *(AIPI)* | Tiêu chí #1 *(nhưng rất dễ bị Weak IV hoặc loãng trục)* | **KHÔNG NHỒI VÀO BÀI NÀY** *(Tránh lạm dụng phương pháp; tách làm Paper 2)* |

### Chi tiết chuyên môn từng hướng & Cơ chế vượt ải Referee #2

#### Hướng 1: Mô hình Bảng Động Two-step System GMM (Blundell & Bond, 1998) + Kiểm chứng Biên Bond (2002)
- **Phương trình:**
  $$U_{i,t} = \rho U_{i,t-1} + \beta' X_{i,t} + \alpha_i + \lambda_t + \varepsilon_{i,t}$$
- **Tại sao cực kỳ ăn điểm:** Mẫu $N=89, T=11$ chính là **miền lý tưởng ("large N, small T")** của System GMM. Cho phép tách rõ **tác động ngắn hạn ($\beta$)** và **tác động dài hạn ($\beta / (1 - \rho)$)**, đồng thời trực tiếp đo lường **hệ số dai dẳng thất nghiệp $\hat{\rho}$ (Hysteresis)** — thực hiện trọn vẹn 100% lời hứa ở Mục 2 BM02 và Mục 5.3 Chương 5.
- **Bẫy kỹ thuật cần khóa chặt trước Referee #2:**
  1. Dùng **Two-step System GMM kèm hiệu chỉnh mẫu nhỏ Windmeijer (2005)** (`plm::pgmm(..., transformation = "ld", collapse = TRUE)` hoặc `pdynmc`).
  2. **Chống bùng nổ biến công cụ (Roodman, 2009):** Gộp ma trận công cụ (`collapse = TRUE`) và giới hạn độ trễ (`lag(2:3)` hoặc `lag(2:4)`) sao cho **tổng số công cụ $< N = 89$** (tốt nhất $\le 50\text{–}65$).
  3. **04 Kiểm định sống còn bắt buộc vượt qua:** (i) AR(1) $p < 0.05$; (ii) **AR(2) $p > 0.10$**; (iii) **Hansen J-test $p \in [0.10, 0.80]$**; (iv) **Kiểm chứng biên Bond (2002):** $\hat{\rho}_{\text{FEM}} < \hat{\rho}_{\text{Sys-GMM}} < \hat{\rho}_{\text{Pooled OLS}}$.

#### Hướng 2: Kiểm chứng Cơ chế Thực nghiệm + Tách 3 tầng Thu nhập + `Region × Year FE` + Định luật Okun Bất đối xứng
- **Tại sao là mũi nhọn ROI cao nhất (Độ khó chỉ 5.5/10 nhưng Tác động 9.5/10):**
  1. **Kiểm chứng trực tiếp giả thuyết "Bộ đệm khu vực phi chính thức" & Nhóm dễ tổn thương:** Tải thêm đúng **4 biến kết quả đồng nguồn WDI/ILO** cho 89 quốc gia (`2015–2025`):
     - `SL.EMP.VULN.ZS`: Tỷ lệ việc làm dễ bị tổn thương (*Vulnerable employment* — biến đại diện chuẩn quốc tế của ILO/World Bank cho **khu vực phi chính thức**).
     - `SL.UEM.1524.ZS`: Tỷ lệ thất nghiệp thanh niên (15–24 tuổi).
     - `SL.UEM.TOTL.FE.ZS` & `SL.UEM.TOTL.MA.ZS`: Tỷ lệ thất nghiệp nữ và nam.
     - *Điểm nổ học thuật:* Nếu tăng trưởng GDP / Độ mở thương mại / GDP bình quân không kéo giảm mạnh thất nghiệp chung nhưng **kéo giảm rõ rệt `Vulnerable Employment` (chuyển dịch lao động từ phi chính thức sang chính thức)** hoặc **kéo giảm mạnh `Youth Unemployment`**, bài báo lập tức có **headline finding** đẳng cấp Scopus Q1.
  2. **Tách 3 tầng thu nhập & `Region × Year FE` ($\mu_{r,t}$):** Chạy tách **Low (13) vs Lower-Middle (37) vs Upper-Middle (39)** và bổ sung TWFE có **tương tác Khu vực × Năm ($\mu_{r,t}$)** để bác bỏ hoàn toàn nghi ngờ rằng *"nhóm Low chỉ phản ánh đặc thù khu vực Sub-Saharan Africa"*.
  3. **Kiểm định Định luật Okun Bất đối xứng:** Tách `lag_GDP_growth` thành pha tăng trưởng dương ($g^+_{i,t-1} = \max(g, 0)$) và pha suy thoái âm ($g^-_{i,t-1} = \min(g, 0)$) kèm kiểm định Wald $H_0: \beta_+ = \beta_-$.

#### Hướng 3: Kinh tế lượng Bảng Thế hệ 2 (Pesaran CIPS + CCEP/IFE + Wild Cluster Bootstrap + Balanced 2015–2024)
1. **Pesaran CIPS (2007)** (`plm::cipstest`) trên tập cân đối `2015–2024` + đối chứng phương trình **sai phân bậc 1 ($\Delta U_{i,t}$ trên $\Delta X_{i,t-1}$)** loại trừ hồi quy giả mạo.
2. **Wild Cluster Bootstrap** (`B = 9,999`, trọng số Webb qua `fwildclusterboot` hoặc `clubSandwich` CR2) thẩm định cho nhóm Low ($G=13$) và tương tác Bảng 4.7.
3. **Balanced Sub-panel 2015–2024** loại năm 2025 còn 51 nước để kiểm tra thiên lệch rơi rụng cuối kỳ.
4. *(Nhánh GĐ4B — Tạp chí Quốc tế):* **Pesaran CCEP (`plm::pcce`) / Interactive Fixed Effects** xử lý nhân tố chung với hệ số tải riêng từng nước ($\gamma_i' f_t$) và kiểm chứng lại `pcdtest()` đưa Pesaran CD từ $3.13$ ($p=0.0018$) về $p > 0.10$.

#### Hướng 4: Hàng rào Suy luận Nhân quả hiện đại (Lead Test + `sensemakr` / Oster + Local Projections IRF)
1. **Wooldridge Strict Exogeneity Lead Test:** Đưa biến tương lai $X_{i,t+1}$ (`lead_Trade`, `lead_GDP_growth`, `lead_log_GDP_pc`) vào TWFE; nếu vô nghĩa thống kê ($p > 0.10$) thì có bằng chứng thực nghiệm phản bác tác động ngược/kỳ vọng.
2. **Phân tích Độ nhạy Biến gây nhiễu ẩn (`sensemakr` — Cinelli & Hazlett, 2020 & Oster, 2019 $\delta^*$):** Tính **Robustness Value ($RV_q$)** và vẽ **Contour Plot (Hình 4.9)** cho `lag_Trade` và `lag_log_GDP_pc` (benchmark `lag_GDP_growth` và `lag_Inflation`) — thay thế hoàn hảo ý tưởng nhét biến AI thô.
3. **Panel Local Projections IRF (Jordà, 2005 — $h = 0, 1, 2, 3$ năm):**
   $$U_{i,t+h} - U_{i,t-1} = \beta_h X_{i,t} + \Gamma_h' W_{i,t-1} + \alpha_{i,h} + \lambda_{t,h} + \varepsilon_{i,t+h}$$
   Vẽ **Đồ thị IRF đa kỳ (Hình 4.10)** dải tin cậy 90% & 95%, khắc phục hạn chế "chỉ nhìn trễ tĩnh 1 năm".

#### Hướng 5: Công cụ Ngoại sinh Bartik Shift-Share IV-2SLS — *Lý do KHÔNG nhồi vào bài này*
Xây dựng Shift-Share IV thương mại song phương (UN Comtrade/CEPII) có độ khó **9.5/10**, tốn 3–4 tháng làm sạch và rủi ro rất cao gặp **Weak IV ($F < 10$)** hoặc vi phạm *Exclusion Restriction*. Bài đã có bộ khung **TWFE + Cơ chế + `sensemakr`/Lead/LP + System GMM + CCEP** là đủ sắc bén cho Scopus Q1–Q2 mà vẫn tinh gọn, tuyệt đối không nhồi nhét.

### Ma trận Chiến lược Chốt Gói Tinh gọn

| Tầng triển khai | Mục tiêu đích | Các phương pháp bổ sung được CHỌN | Tổng số bảng/hình tăng thêm | Lý do tối ưu |
| :--- | :--- | :--- | :--- | :--- |
| **GĐ4A (Bắt buộc — 28/11 đến 20/12/2026)** | **≥ 9.5/10 NCKHSV TDTU** & Trình GVHD duyệt lần 1 | **1.** Hậu kiểm họp 27/11 + Balanced 2015–2024<br>**2.** **Hướng 2** (Cơ chế `Vulnerable` / `Youth` / `Female-Male` + 3 tầng + `Region×Year FE` + Okun bất đối xứng)<br>**3.** **Hướng 4** (Lead Test + `sensemakr` + Local Projections $h=0..3$)<br>**4.** **Hướng 3 cốt lõi** (Pesaran CIPS + Wild Cluster Bootstrap $G=13$) | Chỉ thêm gọn **+3 Bảng** (`Bảng 4.8–4.10`) & **+3 Hình** (`Hình 2.1 DAG`, `Hình 4.9 sensemakr`, `Hình 4.10 IRF`) | Không phá vỡ cấu trúc 5 chương BM02; giải quyết 6/7 tiêu chí Referee #2; tăng chiều sâu kinh tế học & thống kê vượt bậc. |
| **GĐ4B (Chiều sâu — 01/2027 đến 05/2027)** | **Đăng Tạp chí Quốc tế (Scopus Q1–Q2 / SSCI)** & Bảo vệ cấp Khoa/Trường | **1.** Chỉnh sửa theo góp ý GVHD Thầy Phó Kim Hùng<br>**2.** **Hướng 1** (Two-step System GMM + Bond bounds)<br>**3.** **Hướng 3 nâng cao** (`CCEP / Interactive FE` diệt Pesaran CD $p=0.0018$)<br>**4.** Bản thảo Tiếng Anh IMRaD + Online Appendix + Replication Package + Slide bảo vệ | +1 Bảng chính (`System GMM + CCEP`) cho bản thảo Quốc tế *(hoặc đưa vào báo cáo SV nếu GVHD đồng ý)* | Bịt kín tiêu chí #1 & #3 cuối cùng của Referee #2; tạo **2 trụ cột sạch đẹp** (Tĩnh mở rộng + Động/Nhân tố chung đối chứng). |

---

## 5. KẾ HOẠCH THỰC THI GĐ4 CHI TIẾT & PHÂN CÔNG RÕ TỪNG THÀNH VIÊN

### 5.1. Sơ đồ luồng phối hợp & Bàn giao GĐ4A → GĐ4B

```mermaid
flowchart TD
    G3["CỔNG ĐẦU VÀO: Họp nghiệm thu GĐ3 (27/11/2026)<br/>Khóa sổ Draft v1, Script 01–05, Bảng 4.1–4.7, Hình 4.1–4.8"] --> S1

    subgraph P4A1["CHẶNG 4A.1 (28/11 – 03/12/2026): Hậu kiểm GĐ3 & Dữ liệu mở rộng"]
        S1["Kim Chi (Script 06): Sửa Ch.1–2–3.1 + Tải 4 biến cơ chế WDI<br/>(Vulnerable, Youth, Female/Male UEM) → data_extended_mechanisms.RData"]
        S2["Phi Hùng: Cô lập thư mục cũ + Tạo Balanced 2015–2024<br/>(E_balanced_panel.RData) + Vẽ Sơ đồ DAG (Hình 2.1)"]
        S3["Hoàng Dũng: Chốt Checklist sửa lỗi từ họp 27/11<br/>+ Mở khung Mục 4.7 & 4.8 trên Google Docs chung"]
    end

    S1 --> D1["Handoff: data_extended_mechanisms.RData (≤ 20:00 03/12)"]
    S2 --> D2["Handoff: E_balanced_panel.RData (≤ 20:00 03/12)"]

    subgraph P4A2["CHẶNG 4A.2 (04/12 – 11/12/2026): Chạy Gói Nâng cấp Tinh gọn"]
        H["Phi Hùng (Script 07): Pesaran CIPS + Sai phân bậc 1 + Balanced 2015–2024<br/>+ Wild Cluster Bootstrap (G=13) + Lead Test + sensemakr (Bảng 4.8, Hình 4.9)"]
        D["Hoàng Dũng (Script 08): Cơ chế 4 biến kết quả (Bảng 4.9)<br/>+ 3 tầng thu nhập + Region×Year FE + Okun Bất đối xứng (Bảng 4.10)<br/>+ Local Projections IRF h=0..3 (Hình 4.10)"]
        C["Kim Chi: EDA 4 biến cơ chế + Nâng cấp Lý thuyết Ch.2 (Phi chính thức, Okun bất đối xứng, DAG)"]
    end

    D1 --> D
    D1 --> C
    D2 --> H
    D2 --> D

    subgraph P4A3["CHẶNG 4A.3 (12/12 – 20/12/2026): Hoàn thiện Draft v2 & Trình GVHD"]
        M1["Cả nhóm viết tích hợp & Cập nhật Ch.1–5 (12–16/12)"]
        M2["Phi Hùng chuẩn hóa 11 Bảng 3 đường ngang + Hoàng Dũng rà APA 7th & Xuất Draft v2 (17–18/12)"]
        M3["Họp phản biện giả lập Referee #2 (19/12) → Gửi GVHD Thầy Phó Kim Hùng (20/12/2026)"]
    end

    H --> M1
    D --> M1
    C --> M1
    M1 --> M2 --> M3

    subgraph P4B["PHA GĐ4B (01/2027 – 05/2027 — Né thi HK1 & Tết 02/2027)"]
        B1["Chặng 4B.1 (20/01 – 31/03/2027): Sửa theo góp ý GVHD + Script 09<br/>(Hùng: Two-step System GMM + Bond Bounds; Dũng: CCEP/IFE diệt CD;<br/>Chi: Ma trận Literature Q1–Q2 & Response Letter GVHD)"]
        B2["Chặng 4B.2 (01/04 – 10/05/2027): Slide bảo vệ + 25 câu Q&A<br/>+ Replication Package → Nghiệm thu cấp Khoa (Cuối 05/2027)"]
        B3["Chặng 4B.3 (04–06/2027): Chuyển thể Tiếng Anh IMRaD (6.500–8.000 từ)<br/>+ Online Appendix + Cover Letter → Nộp Tạp chí Scopus Q1–Q2"]
    end

    M3 --> B1 --> B2
    B1 --> B3
```

---

### 5.2. Phân công chi tiết — PHA GĐ4A (28/11/2026 – 20/12/2026 | Báo cáo NCKHSV ≥ 9.5/10 trình GVHD)

#### A. Lê Thị Kim Chi (`C2500161`) — Dữ liệu Cơ chế mở rộng, Khung Lý thuyết & Kiểm soát Nhất quán `[Trọng số GĐ4A: 30%]`

- **Đầu vào:** `panel_clean_final.RData` ($N=921$), `data_model_df.RData` ($N=916$), danh sách 89 `iso3c` (Phụ lục A), `BaoCao_ToanVan_5Chuong_Draft1.docx`, biên bản góp ý họp 27/11.
- **Nhiệm vụ & Mốc hạn:**
  1. **Chặng 4A.1 (28/11 – 03/12, hạn 20:00 03/12):**
     - Sửa tồn đọng Ch.1–2–3.1–4.1–4.2 theo biên bản họp 27/11; rà soát đảm bảo không lọt con số cũ (`88 nước`, `N=968`) từ bản thảo cũ `Project Antigravity`.
     - Viết & chạy **`06_Chi_CoChe_DuLieu_MoRong.R`**: dùng gói `WDI` tải riêng **4 chỉ báo cơ chế lao động** cho đúng 89 mã `iso3c` (`2015–2025`): `SL.EMP.VULN.ZS` (*Vulnerable employment* — khu vực phi chính thức), `SL.UEM.1524.ZS` (*Youth unemployment*), `SL.UEM.TOTL.FE.ZS` (*Female unemployment*), `SL.UEM.TOTL.MA.ZS` (*Male unemployment*).
     - Ghép trái (`left_join`) theo khóa `(iso3c, year)` vào `data_model_df` **giữ nguyên vẹn 916 dòng gốc**, kiểm tra tỷ lệ bao phủ, bàn giao `01_Data/data_extended_mechanisms.RData` + `.csv` cho Dũng trước **20:00 ngày 03/12**.
  2. **Chặng 4A.2 (04/12 – 11/12):**
     - Tính thống kê mô tả bổ sung cho 4 biến cơ chế theo 3 tầng thu nhập (`Low / Lower-Middle / Upper-Middle`) và vẽ biểu đồ so sánh tỷ trọng việc làm phi chính thức/thanh niên (300 dpi).
     - **Nâng cấp Chương 2:** Bổ sung lý thuyết khu vực phi chính thức (*Lewis 1954; Fields 2019; ILO 2024*), Định luật Okun bất đối xứng (*Ball et al. 2017; An et al. 2019*), viết đoạn diễn giải **Sơ đồ DAG nhận dạng (Hình 2.1)** cùng Hùng, cập nhật **Bảng 3.1** & **Phụ lục A**.
  3. **Chặng 4A.3 (12/12 – 20/12):** Rà soát chéo khớp nối đầu–cuối (Giả thuyết Chương 2 ↔ Bảng 4.1–4.10 Chương 4 ↔ Chính sách Chương 5), tham gia họp giả lập Referee #2 (19/12).
- **Sản phẩm chốt:** `02_Scripts/06_Chi_CoChe_DuLieu_MoRong.R`, `01_Data/data_extended_mechanisms.RData/.csv`, Chương 1–2–3.1–4.1–4.2 & Phụ lục A chuẩn hóa trên `Draft v2`.

#### B. Nguyễn Phi Hùng (`C2500174`) — Kinh tế lượng Thế hệ 2, Hàng rào Nhân quả (`sensemakr`/Lead) & Chuẩn hóa Bảng `[Trọng số GĐ4A: 35%]`

- **Đầu vào:** `data_model_df.RData` ($N=916$), `panel_clean_final.RData` ($N=921$), `B/C/D_ban_giao.RData`, biên bản họp 27/11.
- **Nhiệm vụ & Mốc hạn:**
  1. **Chặng 4A.1 (28/11 – 03/12, hạn 20:00 03/12):**
     - Cô lập/đánh dấu lưu trữ thư mục bản thảo cũ `Project Antigravity`; sửa tồn đọng Mục 3.2, 4.3–4.4 từ họp 27/11.
     - Tạo **`E_balanced_panel.RData`** (tập con `2015–2024` loại năm 2025 còn 51 nước, kèm tập cân đối hoàn toàn cho kiểm định CIPS) bàn giao cho Dũng trước **20:00 ngày 03/12**.
     - Thiết kế **Sơ đồ DAG nhận dạng nhân quả (`Hinh_2.1_DAG_Nhan_Dang_Nhan_Qua.png`, 300 dpi)** bằng R minh họa $X_{t-1} \rightarrow U_t$, chặn tác động ngược, $\alpha_i, \lambda_t, \gamma_i' f_t$ và vị trí biến gây nhiễu ẩn $Z_{i,t}$ (AI/thể chế).
  2. **Chặng 4A.2 (04/12 – 11/12, hạn 18:00 11/12):**
     - Viết & chạy **`07_Hung_ThamDinh_TheHe2_va_DoNhay.R`** gồm 5 mô-đun cốt lõi:
       1. *Pesaran CIPS (2007)* (`plm::cipstest`) kiểm định tính dừng thế hệ 2 cho 8 biến lõi + đối chứng **sai phân bậc 1 ($\Delta U_{i,t}$ trên $\Delta X_{i,t-1}$)**.
       2. *Balanced Sub-panel 2015–2024* kiểm tra thiên lệch rơi rụng năm 2025.
       3. *Wild Cluster Bootstrap* (`B = 9,999`, trọng số Webb qua `fwildclusterboot`, dự phòng `clubSandwich` CR2 Bell–McCaffrey) cho nhóm Low ($G=13$) & tương tác Bảng 4.7.
       4. *Wooldridge Strict Exogeneity Lead Test ($X_{i,t+1}$):* Đưa `lead_Trade`, `lead_GDP_growth`, `lead_log_GDP_pc` vào TWFE kiểm định giả thuyết không có tác động ngược.
       5. *Phân tích Độ nhạy Biến gây nhiễu ẩn (`sensemakr` — Cinelli & Hazlett, 2020 & Oster $\delta^*$):* Tính **Robustness Value ($RV_{q=1}$, $RV_{q=1,\alpha=0.05}$)** cho `lag_Trade` và `lag_log_GDP_pc` (benchmark `lag_GDP_growth`, `lag_Inflation`), xuất **Bảng 4.8** & **Contour Plot `Hinh_4.9_Do_Nhay_Bien_An_Sensemakr.png` (300 dpi)**.
     - Bàn giao `F_ban_giao_GD4A_Hung.RData` cho Dũng trước **18:00 ngày 11/12**.
  3. **Chặng 4A.3 (12/12 – 20/12):** Viết Mục 3.2.4, Mục 4.7 (Bảng 4.8 & Hình 4.9), Phụ lục B (`00–08`), **chuẩn hóa đồng bộ 100% 11 Bảng (`Bảng 3.1`, `4.1–4.10`)** theo chuẩn 3 đường ngang, 4 chữ số thập phân & khớp tuyệt đối số liệu R.
- **Sản phẩm chốt:** `02_Scripts/07_Hung_ThamDinh_TheHe2_va_DoNhay.R`, `E_balanced_panel.RData`, `F_ban_giao_GD4A_Hung.RData`, `Bang_4.8`, `Hinh_2.1`, `Hinh_4.9`, toàn bộ 11 bảng chuẩn hóa.

#### C. Cao Hoàng Dũng (`C2500165`) — Cơ chế Thực nghiệm, Bất đối xứng Okun, Local Projections & Tổng biên tập Draft v2 `[Trọng số GĐ4A: 35%]`

- **Đầu vào:** `data_extended_mechanisms.RData` (từ Chi ≤ 03/12), `E_balanced_panel.RData` (từ Hùng ≤ 03/12), `F_ban_giao_GD4A_Hung.RData` (từ Hùng ≤ 11/12), `Draft v1` & biên bản họp 27/11.
- **Nhiệm vụ & Mốc hạn:**
  1. **Chặng 4A.1 (28/11 – 03/12):**
     - Chốt Checklist chỉnh sửa sau họp 27/11 cho 3 thành viên; dựng khung Mục 4.7–4.8 trên Google Docs chung.
  2. **Chặng 4A.2 (04/12 – 11/12, hạn 22:00 11/12):**
     - Viết & chạy **`08_Dung_CoChe_BatDoiXung_va_LocalProjections.R`** (dùng `plm` / `fixest::feols`, giữ chuẩn `Arellano HC1 Cluster-SE`):
       1. *Kiểm chứng Cơ chế Thực nghiệm (Bảng 4.9):* TWFE lần lượt trên 5 biến phụ thuộc: (1) Thất nghiệp chung *(đối chứng)*, (2) **Việc làm dễ bị tổn thương / Phi chính thức (`SL.EMP.VULN.ZS`)**, (3) **Thất nghiệp thanh niên (`SL.UEM.1524.ZS`)**, (4) **Thất nghiệp nữ**, (5) **Thất nghiệp nam**.
       2. *Phân tầng 3 nhóm, `Region × Year FE` & Okun Bất đối xứng (Bảng 4.10):* Tách **Low (13) vs Lower-Middle (37) vs Upper-Middle (39)**; thêm cột **Khu vực × Năm ($\mu_{r,t}$)** khử nhiễu địa lý Sub-Saharan Africa; và cột **Okun Bất đối xứng** tách `lag_GDP_pos` ($\max(g,0)$) vs `lag_GDP_neg` ($\min(g,0)$) kèm kiểm định Wald $H_0: \beta_+ = \beta_-$.
       3. *Panel Local Projections (Jordà, 2005 — $h = 0, 1, 2, 3$ năm):* Ước lượng $U_{i,t+h} - U_{i,t-1}$ theo cú sốc Độ mở thương mại, Tăng trưởng GDP, GDP bình quân và Lạm phát (kiểm soát $U_{i,t-1}$ & hai chiều), xuất **`Hinh_4.10_Local_Projections_IRF.png` (300 dpi)** kèm dải tin cậy 90% & 95% và chú thích $N_h$.
     - Đóng gói `G_ban_giao_GD4A_Dung.RData`.
  3. **Chặng 4A.3 (12/12 – 20/12):**
     - Viết Mục 3.3 mở rộng, Mục 4.8 (Bảng 4.9–4.10 & Hình 4.10), nâng cấp toàn bộ **Chương 5** (gắn chính sách trực tiếp vào cơ chế phi chính thức/thanh niên/suy thoái bất đối xứng và liên hệ Việt Nam).
     - Rà soát APA 7th, cập nhật Abstract (Việt + Anh), xuất chốt **`BaoCao_NCKH_LMICs_ToanVan_Draft2_TrinhGVHD.docx` (18/12)**, điều phối **Họp Phản biện giả lập Referee #2 (19/12)** và **gửi GVHD Thầy Phó Kim Hùng ngày 20/12/2026**.
- **Sản phẩm chốt:** `02_Scripts/08_Dung_CoChe_BatDoiXung_va_LocalProjections.R`, `G_ban_giao_GD4A_Dung.RData`, `Bang_4.9`, `Bang_4.10`, `Hinh_4.10`, `Draft v2` trình GVHD.

---

### 5.3. Phân công chi tiết — PHA GĐ4B (01/2027 – 05/2027 | Sửa GVHD, System GMM + CCEP Quốc tế & Bảo vệ Hội đồng)

*(Chủ động né cao điểm thi cuối kỳ HK1 và kỳ nghỉ Tết Nguyên Đán tháng 02/2027)*

| Chặng & Thời gian | Lê Thị Kim Chi (`30%`) | Nguyễn Phi Hùng (`35%`) | Cao Hoàng Dũng (`35%`) | Đầu ra bắt buộc |
| :--- | :--- | :--- | :--- | :--- |
| **Chặng 4B.1: Sửa góp ý GVHD & Chạy Động/Thế hệ 2**<br>*(20/01 – 31/03/2027)* | - Chỉnh sửa Ch.1–2 theo nhận xét GVHD.<br>- Lập **Ma trận Tổng quan 30 bài Scopus Q1–Q2 (2015–2026)** về Okun, Informal Labor, System GMM tại LMICs.<br>- Soạn **Response Letter** giải trình từng góp ý GVHD. | - Viết phần 1 **`09_Hung_Dung_SystemGMM_va_CCEP.R`**: Chạy **Two-step System GMM** (`plm::pgmm` / `pdynmc`, Windmeijer SE, `collapse = TRUE`, công cụ $< 89$), xuất AR(1)/AR(2), Hansen J, Diff-in-Hansen, **Biên Bond (2002)** ($\hat{\rho}_{FE} < \hat{\rho}_{GMM} < \hat{\rho}_{OLS}$) và hệ số dài hạn $\beta/(1-\rho)$. | - Viết phần 2 **`09_Hung_Dung_SystemGMM_va_CCEP.R`**: Chạy **Pesaran CCEP (`plm::pcce`) / Interactive FE** khử nhân tố chung $\gamma_i' f_t$; kiểm tra `pcdtest()` chứng minh Pesaran CD giảm về $p > 0.10$.<br>- Hợp nhất kết quả vào `Draft v3` (nếu GVHD duyệt đưa vào báo cáo SV, hoặc khóa cho bản thảo Quốc tế). | `09_Hung_Dung_SystemGMM_va_CCEP.R`, `Bang_QuocTe_SystemGMM_CCEP`, `Draft v3` sau góp ý GVHD |
| **Chặng 4B.2: Đóng gói Nghiệm thu NCKHSV ≥ 9.5/10**<br>*(01/04 – 10/05/2027)* | - Thiết kế bộ **Slide bảo vệ** (20–22 slide chuẩn TDTU, ít chữ, nhiều đồ thị 300 dpi).<br>- Chuẩn bị **8 câu Q&A** (Lý thuyết, mẫu 89 nước, WDI).<br>- Hoàn tất hồ sơ hành chính nộp Khoa. | - Đóng gói **Replication Package** chuẩn quốc tế (`run_all.R`, `00–09`, `README.md`, `sessionInfo()`, MD5 checksum, đưa lên GitHub/OSF).<br>- Chuẩn bị **9 câu Q&A** (Chẩn đoán, CIPS, Wild Bootstrap, `sensemakr`, System GMM).<br>- Soát lỗi bảng/số liệu lần cuối. | - Xây dựng kịch bản trình bày 15 phút (5 phút/người).<br>- Chuẩn bị **8 câu Q&A** (TWFE, Cơ chế phi chính thức/thanh niên, Local Projections, CCEP, Chính sách).<br>- Chủ trì **2 buổi Mock Defense** bấm giờ & chất vấn gắt. | **Báo cáo NCKHSV Final**, **Slide + 25 câu Q&A**, **Replication Package** (Nghiệm thu Khoa cuối 05/2027) |
| **Chặng 4B.3: Chuyển thể & Nộp Tạp chí Quốc tế**<br>*(04 – 06/2027, cùng GVHD Thầy Phó Kim Hùng)* | - Biên tập **Section 1 & 2** tiếng Anh (~1.800 từ) súc tích chuẩn tạp chí.<br>- Chuẩn hóa 100% DOI/BibTeX danh mục TLTK. | - Biên tập **Section 3 & 4.1–4.3** tiếng Anh (~2.800 từ) + **Online Appendix** (bảng phụ, danh sách 89 nước, biểu đồ mở rộng). | - Biên tập **Abstract (200 từ), Highlights, Section 4.4–4.5 & Section 5** (~2.400 từ) + **Cover Letter**.<br>- Nộp bài sau khi GVHD duyệt ngôn ngữ/chuyên môn. | **Bản thảo tiếng Anh IMRaD (6.500–8.000 từ)** + Online Appendix + Cover Letter.<br>*Đích nộp phân tầng:*<br>• Tham vọng Q1: *Economic Modelling* / *World Development*<br>• Khả thi cao Q1–Q2: *Empirical Economics* / *Applied Economics* / *Journal of Policy Modeling* / *Journal of Economic Studies* |

---

## 6. KẾ HOẠCH KIỂM CHỨNG & NGƯỠNG CHẤP NHẬN (VERIFICATION PLAN)

Mọi script mới (`06–09`) bắt buộc tích hợp `stopifnot()` ở cuối script và chỉ được nghiệm thu khi thỏa mãn bảng ngưỡng chuẩn Phản biện Quốc tế sau:

| Script / Kiểm định | Tiêu chí định lượng bắt buộc đạt (Pass Criteria) | Hành động dự phòng (Fallback / Re-plan) |
| :--- | :--- | :--- |
| **`06_Chi_CoChe_DuLieu_MoRong.R`** | Khớp đúng 89 `iso3c`, giữ nguyên `nrow == 916`, không trùng khóa `(iso3c, year)`, độ bao phủ mỗi biến cơ chế $\ge 85\%$ trên 916 dòng. | Nếu biến nào thiếu $> 25\%$, ghi rõ cỡ mẫu $N$ riêng trong Bảng 4.9 và cân nhắc bổ sung `SL.AGR.EMPL.ZS` (tỷ trọng lao động nông nghiệp). |
| **`07_Hung` — Pesaran CIPS & Sai phân bậc 1** | Báo cáo đủ thống kê CIPS và p-value cho 8 biến (mức & sai phân bậc 1); kiểm chứng cột $\Delta U_{i,t}$ trên $\Delta X_{i,t-1}$. | Nếu mất cân đối làm `cipstest()` lỗi, chạy trên tập cân đối hoàn toàn $T=10$ năm (`2015–2024`, $N_{\text{bal}} \ge 70$ nước) và ghi chú minh bạch. |
| **`07_Hung` — Wild Cluster Bootstrap ($G=13$)** | Tối thiểu `B = 9,999` lần lặp, trọng số Webb, cố định `set.seed(20261127)`. | Nếu `fwildclusterboot` lỗi biên dịch trên R 4.5.2 Windows, chuyển sang `clubSandwich::vcovCR(..., type = "CR2")` (Bell–McCaffrey Satterthwaite). |
| **`07_Hung` — Lead Test & `sensemakr`** | Lead Test ($X_{i,t+1}$): kỳ vọng $p > 0.10$; `sensemakr`: báo cáo đủ $RV_{q=1}$, $RV_{q=1,\alpha=0.05}$ và bội số benchmark (`1x`, `2x`, `3x` `lag_GDP_growth`). | Nếu `lead_Trade` bất ngờ có $p < 0.05$, **tuyệt đối không giấu**: ghi nhận dấu hiệu phản ứng kỳ vọng/tác động ngược và đẩy trọng tâm sang **System GMM (GĐ4B)**. |
| **`08_Dung` — Cơ chế, 3 tầng, `Region×Year FE` & LP** | 100% giữ chuẩn `Arellano HC1 Cluster-SE`; báo cáo Wald test $H_0: \beta_+ = \beta_-$; biểu đồ IRF ghi rõ $N_h$ tại từng $h=0,1,2,3$. | Cỡ mẫu giảm dần theo chân trời $h$ phải được hiển thị minh bạch ngay dưới Hình 4.10. |
| **`09_Hung_Dung` — Two-step System GMM & CCEP** | **System GMM:** (1) Số công cụ $< 89$ ($\le 65$); (2) AR(1) $p < 0.05$; (3) AR(2) $p > 0.10$; (4) Hansen J $p \in [0.10, 0.80]$; (5) $\hat{\rho}_{FE} < \hat{\rho}_{GMM} < \hat{\rho}_{OLS}$. **CCEP:** Pesaran CD giảm mạnh (mục tiêu $p > 0.10$). | Nếu Hansen $p$ ngoài $[0.10, 0.80]$, tinh chỉnh cửa sổ trễ công cụ (`lag(2:3)`, `lag(3:4)`) và tách rõ biến nội sinh vs tiền định. |
| **Đối soát văn bản & Tái lập** | Khớp 100% tới chữ số thập phân thứ 4 giữa R output và 11 Bảng/văn bản; sạch tuyệt đối tàn dư từ bản thảo cũ `Project Antigravity`. | Đóng gói `run_all.R` chạy lại toàn bộ `00–09` không lỗi trước khi xuất bản final. |

---

## 7. 04 QUYẾT ĐỊNH CẦN XÁC NHẬN SAU CUỘC HỌP NGHIỆM THU GĐ3 (27/11/2026)

1. **Lộ trình gói nâng cấp (GĐ4A vs GĐ4B):** Chốt chia 2 tầng tinh gọn (*GĐ4A: Hướng 2 + Hướng 4 + CIPS/Wild Bootstrap/Balanced trình GVHD ngày 20/12; GĐ4B: System GMM + CCEP*) hay đưa thẳng System GMM vào GĐ4A?
2. **Xử lý ý tưởng AI:** Thống nhất **không đưa AI vào mô hình chính** (dùng `sensemakr` chứng minh chống biến ẩn + tách Paper 2), hay thử thêm **01 tiểu mục phụ lục** tương tác `IMF AIPI 2023 × Post2023`?
3. **Lịch thi cuối HK1 thực tế của nhóm:** Xác nhận khung **28/11 – 20/12/2026** của GĐ4A có bị cấn lịch thi TDTU của 3 thành viên không để điều chỉnh ngày chốt chặn.
4. **Triển khai khởi tạo mã nguồn `06–08`:** Sau khi chốt xong 3 mục trên (và nghiệm thu GĐ3 ngày 27/11), bắt đầu khởi tạo khung script R `06_Chi_CoChe_DuLieu_MoRong.R`, `07_Hung_ThamDinh_TheHe2_va_DoNhay.R` và `08_Dung_CoChe_BatDoiXung_va_LocalProjections.R`.
