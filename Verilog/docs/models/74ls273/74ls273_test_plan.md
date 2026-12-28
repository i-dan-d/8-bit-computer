# Test plan: `sn74ls273` (8 flip-flop D kích cạnh lên, xóa bất đồng bộ)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** SN74LS273 (TI, PDIP-20 / N package).
- **Chức năng / hàm logic:** 8 flip-flop D kích cạnh lên (`posedge cp_clk`) dùng chung chân clock `cp_clk`; chân `mr_n` xóa bất đồng bộ tích cực mức thấp (đưa cả 8 đầu ra `q1..q8` về `0`).
- **Datasheet:** SDLS090 – October 1976 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *`CLR` (`mr_n`) → `Q`:* `tPHL` typ `18 ns`, max `27 ns`.
  - *`CLK` (`cp_clk`) → `Q`:* `tPLH` typ `17 ns`, max `27 ns`; `tPHL` typ `18 ns`, max `27 ns`.
- **Phạm vi:** Chốt dữ liệu 8 bit theo cạnh lên `cp_clk`, reset bất đồng bộ (`mr_n`), `x`/`z` ở đầu vào và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Điều khiển: `mr_n = 1`, `cp_clk = 11`
  - Nhóm 1–4: `q1 = 2`, `d1 = 3`; `d2 = 4`, `q2 = 5`; `q3 = 6`, `d3 = 7`; `d4 = 8`, `q4 = 9`
  - Nhóm 5–8: `q5 = 12`, `d5 = 13`; `d6 = 14`, `q6 = 15`; `q7 = 16`, `d7 = 17`; `d8 = 18`, `q8 = 19`
  - Nguồn: `GND = 10`, `VCC = 20` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `mr_n = 0` → `Q = 8'b0000_0000` (bất đồng bộ, không phụ thuộc `cp_clk`, `D`).
  - `mr_n = 1`, cạnh lên `cp_clk` (`0 → 1`) → `Q = D` (chốt dữ liệu 8 bit).
  - `mr_n = 1`, `cp_clk` giữ mức ổn định (`0`, `1`) hoặc cạnh xuống (`1 → 0`) → giữ nguyên `Q` (Hold).

## Test case

- **L273-010 (Reset bất đồng bộ `mr_n`):** Chốt `Q = 8'hFF`. Giữ `cp_clk` cố định (thử cả mức `0` và `1`), kéo `mr_n` xuống `0`. Mong đợi: `{q8..q1}` lập tức về `8'h00` (không chờ cạnh lên `cp_clk`). Sau đó nhả `mr_n = 1` trong khi `D = 8'hAA` và chưa có xung clock, xác nhận `Q` vẫn giữ `8'h00`.
- **L273-011 (Chốt dữ liệu 8 bit tại cạnh lên `cp_clk`):** Giữ `mr_n = 1`. Lần lượt đưa các mẫu `D = 8'h00, 8'hFF, 8'hAA, 8'h55, 8'h0F, 8'hF0` và tạo cạnh lên `cp_clk`. Mong đợi: sau mỗi cạnh lên, `Q` bằng đúng `D` (6 checks).
- **L273-012 (Xác nhận không chốt ở cạnh xuống và mức ổn định):** Giữ `mr_n = 1`, đang lưu `Q = 8'hAA`. Đổi `D` sang `8'h55` khi `cp_clk` đang ở mức `1`, tạo cạnh xuống `cp_clk` (`1 → 0`), và tiếp tục đổi `D` sang `8'hFF` khi `cp_clk` ở mức `0`. Mong đợi: `Q` vẫn giữ nguyên `8'hAA`.
- **L273-020 (`x` và `z` ở đầu vào):**
  - Khi đang Reset (`mr_n = 0`), áp `x` hoặc `z` lên `d1..d8` → mong đợi `Q === 8'h00` (dùng phép so sánh tuyệt đối `===` / `!==`).
  - Khi `mr_n = 1`, áp `x` hoặc `z` vào từng bit `d` tại cạnh lên `cp_clk` → kiểm tra bit ngõ ra tương ứng phản ánh `x`, sau đó thoát được về `8'h00` khi kéo `mr_n = 0`.
- **L273-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện Reset, chốt `8'hAA`, chốt `8'h55`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `Q` đổi đúng giữa `8'h00`, `8'hAA` và `8'h55`.
- **L273-040 (`tPHL` từ `CLR` (`mr_n`) → `Q`):** Chốt `Q = 8'hFF`, kéo `mr_n` xuống `0` tại `t0`. Kiểm tra `Q` còn `8'hFF` tại `t0 + 18 ns - 0.1 ns` và đã về `8'h00` tại `t0 + 18 ns + 0.1 ns`. Chạy lại với `27 ns` (max).
- **L273-041 (`tPLH` / `tPHL` từ `CLK` (`cp_clk`) → `Q`):** Giữ `mr_n = 1`.
  - `tPLH` (`8'h00 → 8'hFF`): kiểm tra trước/sau mốc `17 ns` (typ) và `27 ns` (max) `± 0.1 ns`.
  - `tPHL` (`8'hFF → 8'h00`): kiểm tra trước/sau mốc `18 ns` (typ) và `27 ns` (max) `± 0.1 ns`.
- **L273-050 (Dịch bit đơn / Bắt lỗi nối nhầm cặp `d`/`q`):** Lần lượt nạp `D = 8'b0000_0001` dịch trái đến `8'b1000_0000` qua 8 cạnh lên `cp_clk`. Mong đợi: từng chân `q1..q8` lên `1` đúng thứ tự (lưu ý trên vỏ PDIP-20, thứ tự `d` và `q` xen kẽ nhau theo từng cặp như `q1=2, d1=3`, `d2=4, q2=5`).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map trong test plan khớp với chú thích pin RTL và mapping bit/port trong testbench.
- [ ] Pin map, điều kiện đo và 2 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS090`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L273-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |
| L273-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls273_typ.log`; `sim\logs\tb_sn74ls273_max.log` | 4b4a21805b93fafbb688399b40a56c862b7dde0c |

## Ghi chú

- Lưu ý trong máy tính 8-bit: `SN74LS273` **không có chân enable/load riêng** — nếu dùng làm Output Register, bạn phải gating xung `cp_clk` (hoặc giữ ổn định dữ liệu) bên ngoài để điều khiển thời điểm chốt.
- Trên sơ đồ TI, `mr_n` là `CLR` (active-low) và `cp_clk` là `CLK`; cần giữ nhất quán tên port giữa file RTL, Testbench và Test plan này.
- Pin map đã được đối chiếu PASS giữa plan, chú thích chân RTL và mapping bit/port trong testbench: `mr_n` pin 1, `q1=2/d1=3`, `d2=4/q2=5`, `q3=6/d3=7`, `d4=8/q4=9`, `GND=10`, `cp_clk=11`, `q5=12/d5=13`, `d6=14/q6=15`, `q7=16/d7=17`, `d8=18/q8=19`, `VCC=20`. Mục xác minh theo PDF TI vẫn để riêng.
- L273-020 ban đầu cho thấy RTL chép `z` từ `D` trực tiếp vào thanh ghi, làm `Q` của một flip-flop trông như đang high-Z. Vì 74LS273 không có ngõ ra tri-state, model hiện chuẩn hóa mẫu `x`/`z` được chốt thành `x`; yêu cầu test plan không thay đổi.
- ModelSim Intel FPGA Edition 2020.1: typical và maximum đều `69 checks`, `0 errors`; mọi test ID PASS. Log: `sim\logs\tb_sn74ls273_typ.log` và `sim\logs\tb_sn74ls273_max.log`.