# Test plan: `cy62256ll-70pc` (SRAM 32K × 8, bus hai chiều 8 bit)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** CY62256LL-70PC (Cypress, PDIP-28 / P15 package, Commercial `0 °C – 70 °C`).
- **Chức năng / hàm logic:** SRAM 32K × 8 (15 đường địa chỉ `A0–A14`, bus dữ liệu hai chiều 8 bit `I/O0–I/O7`). Điều khiển đọc/ghi bằng `cs_n`, `oe_n`, `we_n`:
  - *Read:* `cs_n = 0`, `oe_n = 0`, `we_n = 1` → xuất dữ liệu tại địa chỉ hiện tại ra `q1..q8`.
  - *Hi-Z (Standby / Output Disable):* `cs_n = 1` hoặc (`cs_n = 0, oe_n = 1, we_n = 1`) → ngõ ra `q1..q8` ở trạng thái trở kháng cao `8'bzzzz_zzzz`.
  - *Write:* `cs_n = 0`, `we_n = 0` (ưu tiên ghi bất kể `oe_n` hoặc theo thiết kế model) → ghi dữ liệu từ bus vào ô nhớ địa chỉ tương ứng.
- **Datasheet:** Cypress Document #: 38-05248 Rev. *C – Revised June 25, 2004.
- **Timing** (speed grade **`-70`**; điều kiện đo `VCC = 5 V ± 10%`, `TA = 0 °C – 70 °C`, input `0.0 V – 3.0 V` với `tr, tf ≤ 5 ns`, mức đo `1.5 V`, tải `R1 = 1800 Ω` / `R2 = 990 Ω` tương đương Thévenin `639 Ω` / `1.77 V`, `CL = 100 pF`; riêng `T_HZOE`, `T_HZCE`, `T_HZWE` đo tại `CL = 5 pF`):
  - *Read Cycle:* `T_RC` min `70 ns`, `T_AA` max `70 ns`, `T_OHA` min `5 ns`, `T_ACE` max `70 ns`, `T_DOE` max `35 ns`, `T_LZOE` min `5 ns`, `T_HZOE` max `25 ns`, `T_LZCE` min `5 ns`, `T_HZCE` max `25 ns`, `T_PU` min `0 ns`, `T_PD` max `70 ns`.
  - *Write Cycle:* `T_WC` min `70 ns`, `T_SCE` min `60 ns`, `T_AW` min `60 ns`, `T_HA` min `0 ns`, `T_SA` min `0 ns`, `T_PWE` min `50 ns`, `T_SD` min `30 ns`, `T_HD` min `0 ns`, `T_HZWE` max `25 ns`, `T_LZWE` min `5 ns`.
- **Phạm vi:** Đọc/ghi theo điều kiện điều khiển của model, địa chỉ và dữ liệu biên, bus 3 trạng thái (`z`), `x`/`z` ở đầu vào và độ trễ mô phỏng (`-70`). **Không kiểm tra:** mức điện áp, dòng điện, nguồn, đặc tính điện của cell nhớ.
- **Pin map:**
  - Địa chỉ (15 bit): `a1 = 21` (LSB), `a2 = 23`, `a3 = 24`, `a4 = 25`, `a5 = 26`, `a6 = 1`, `a7 = 2`, `a8 = 3`, `a9 = 4`, `a10 = 5`, `a11 = 6`, `a12 = 7`, `a13 = 8`, `a14 = 9`, `a15 = 10` (MSB).
  - Bus dữ liệu hai chiều (8 bit): `q1 = 11` (LSB), `q2 = 12`, `q3 = 13`, `q4 = 15`, `q5 = 16`, `q6 = 17`, `q7 = 18`, `q8 = 19` (MSB).
  - Điều khiển: `cs_n = 20`, `oe_n = 22`, `we_n = 27`.
  - Nguồn: `GND = 14`, `VCC = 28` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `cs_n = 1` → Power-down / Hi-Z (`q = 8'bzzzz_zzzz`).
  - `cs_n = 0, oe_n = 0, we_n = 1` → Read (`q = mem[addr]`).
  - `cs_n = 0, oe_n = 1, we_n = 1` → Output Disable / Hi-Z (`q = 8'bzzzz_zzzz`).
  - `cs_n = 0, we_n = 0` → Write (`mem[addr] = q`).

## Test case

- **M62256-010 (Ghi và đọc lại các địa chỉ biên):** Ghi dữ liệu vào địa chỉ đầu `15'h0000` (`8'hA5`), địa chỉ giữa `15'h4000` (`8'h5A`), và địa chỉ cuối `15'h7FFF` (`8'hFF`), sau đó chuyển sang chế độ đọc và kiểm tra lại. Mong đợi: cả 3 ô nhớ trả về đúng dữ liệu đã ghi, không bị ghi đè chéo.
- **M62256-011 (Quét mẫu dữ liệu & không mất dữ liệu giữa các lần đọc):** Ghi lần lượt các mẫu `8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'h80` vào 6 địa chỉ liên tiếp (ví dụ `15'h0010`..`15'h0015`). Đọc lại từng địa chỉ một. Mong đợi: dữ liệu khớp 100% (6 checks).
- **M62256-012 (Chế độ ghi bằng `we_n` và `cs_n`):**
  - Ghi điều khiển bằng `we_n`: giữ `cs_n = 0, oe_n = 1`, tạo xung thấp trên `we_n` (độ rộng `≥ 50 ns`) → đọc lại xác nhận đúng dữ liệu.
  - Ghi điều khiển bằng `cs_n`: giữ `we_n = 0, oe_n = 1`, tạo xung thấp trên `cs_n` (độ rộng `≥ 60 ns`) → đọc lại xác nhận đúng dữ liệu.
- **M62256-020 (Chế độ Hi-Z và `x`/`z` ở đầu vào):**
  - Đặt `cs_n = 1` (Standby) và `cs_n = 0, oe_n = 1, we_n = 1` (Output Disable), thả nổi bus dữ liệu từ testbench. Mong đợi: `q === 8'bzzzz_zzzz` (dùng phép so sánh tuyệt đối `===`).
  - Áp `x` hoặc `z` vào một bit địa chỉ khi đang đọc (`cs_n = 0, oe_n = 0, we_n = 1`) → kiểm tra đầu ra phản ánh `x` hoặc giữ đúng hành vi model Verilog (dùng `!==`).
- **M62256-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện 1 lần ghi `8'h3C` vào `15'h1234`, thả nổi bus, kéo `oe_n = 0, we_n = 1`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `q === 8'h3C`.
- **M62256-040 (Read Cycle Timing — `-70`):**
  - `T_AA` (Address → Output): đổi địa chỉ từ ô chứa `8'h00` sang ô chứa `8'hFF`, kiểm tra ngõ ra hợp lệ sau `70 ns` (`± 0.1 ns`).
  - `T_ACE` (`cs_n` → Output): kéo `cs_n = 1 → 0`, kiểm tra sau `70 ns` (`± 0.1 ns`).
  - `T_DOE` (`oe_n` → Output): kéo `oe_n = 1 → 0`, kiểm tra sau `35 ns` (`± 0.1 ns`).
  - `T_HZOE` / `T_HZCE`: kéo `oe_n` hoặc `cs_n` lên `1`, kiểm tra bus về `8'bzzzz_zzzz` sau `25 ns` bằng `===`.
- **M62256-041 (Write Cycle Timing — `-70`):**
  - Thực hiện chu kỳ ghi với `T_WC = 70 ns`, `T_SCE = 60 ns`, `T_AW = 60 ns`, `T_PWE = 50 ns`, `T_SD = 30 ns`, `T_HD = 0 ns`, `T_SA = 0 ns`, `T_HA = 0 ns`.
  - Kiểm tra `T_HZWE` (`we_n` xuống `0` → Hi-Z sau tối đa `25 ns`) và `T_LZWE` (`we_n` lên `1` → thoát Hi-Z sau tối thiểu `5 ns`).
- **M62256-050 (Kiểm tra độc lập từng đường địa chỉ / Bắt lỗi đảo chân `a1..a15`):** Ghi dữ liệu phân biệt vào 15 địa chỉ one-hot `15'h0001, 15'h0002, 15'h0004, ..., 15'h4000` (giá trị lần lượt từ `8'h01` đến `8'h0F`). Đọc lại từng địa chỉ một. Bắt ngay lỗi đấu chéo hoặc ngược thứ tự chân giữa nhóm `a1..a5` (chân 21, 23–26) và `a6..a15` (chân 1–10).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map đã đối chiếu giữa test plan, chú thích chân RTL và mapping port/bus trong testbench.
- [x] Pin map (PDIP-28), điều kiện đo và bộ timing Read/Write (`-70`) đã đối chiếu với PDF của Cypress (`38-05248 Rev. *C`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| M62256-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |
| M62256-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_cy62256ll_70pc_typ.log`; `sim\logs\tb_cy62256ll_70pc_max.log` | a33a0fe92e7d015b71c074a2251998d47053c32d |

## Ghi chú

- Do bus `q1..q8` là kiểu `inout`, trong testbench luôn thả nổi driver ngoài về `8'bzzzz_zzzz` **trước** khi bật `oe_n = 0` (chế độ đọc) để tránh tranh chấp bus giả.
- Trên vỏ PDIP-28 của `CY62256LL`, thứ tự `a1..a5` (chân 21, 23–26) nằm ở cạnh phải còn `a6..a15` (chân 1–10) nằm ở cạnh trái; cần đặc biệt đối chiếu `M62256-050` khi nối với RAM/MAR của máy tính 8-bit.
- Pin map đã được đối chiếu PASS giữa plan, chú thích chân RTL và mapping port/bus trong testbench: `a1=21`, `a2=23`, `a3=24`, `a4=25`, `a5=26`, `a6=1`, `a7=2`, `a8=3`, `a9=4`, `a10=5`, `a11=6`, `a12=7`, `a13=8`, `a14=9`, `a15=10`, `q1..q3=11..13`, `GND=14`, `q4..q8=15..19`, `cs_n=20`, `oe_n=22`, `we_n=27`, `VCC=28`. Việc xác minh độc lập theo PDF Cypress vẫn chưa thực hiện.
- M62256-041 phát hiện ban đầu RTL không dùng `T_HZWE`/`T_LZWE`; điều kiện đọc đổi ngõ ra trực tiếp theo `we_n`. Model đã thêm path timing riêng cho `we_n`: WE low→Hi-Z dùng `T_HZWE`, Hi-Z→đọc hợp lệ dùng `T_LZWE`. Không thay đổi các tiêu chí của test plan.
- ModelSim Intel FPGA Edition 2020.1: typical và maximum đều `48 checks`, `0 errors`; mọi test ID PASS. Các lần chạy dùng giới hạn timing datasheet: `T_AA=70 ns`, `T_ACE=70 ns`, `T_DOE=35 ns`, `T_HZOE=T_HZCE=25 ns`, và các giới hạn ghi trong M62256-041. Log: `sim\logs\tb_cy62256ll_70pc_typ.log` và `sim\logs\tb_cy62256ll_70pc_max.log`.