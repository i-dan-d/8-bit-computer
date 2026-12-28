# Test plan: `sn74ls245` (Bộ đệm/thu phát bus hai chiều 8 bit)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** SN74LS245 (TI, PDIP-20 / N package).
- **Chức năng / hàm logic:** Bộ đệm/thu phát bus hai chiều 8 bit (Octal bus transceiver with 3-state outputs). Khi `ce_n = 0`: `dir = 1` truyền `A → B` (phía `A` nhận, phía `B` lái); `dir = 0` truyền `B → A` (phía `B` nhận, phía `A` lái). Khi `ce_n = 1`: cách ly cả hai bus ở trạng thái trở kháng cao (`z`).
- **Datasheet:** SDLS146B – October 1976 – Revised September 2016.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 667 Ω`, `CL = 45 pF`; riêng `tPLZ`/`tPHZ` đo tại `CL = 5 pF`):
  - *Propagation delay (`A` ↔ `B`):* `tPLH` typ `8 ns`, max `12 ns`; `tPHL` typ `8 ns`, max `12 ns`.
  - *Output Enable:* `tPZL` typ `27 ns`, max `40 ns`; `tPZH` typ `25 ns`, max `40 ns`.
  - *Output Disable:* `tPLZ` typ `15 ns`, max `25 ns`; `tPHZ` typ `15 ns`, max `28 ns`.
- **Phạm vi:** Hướng truyền `A → B` / `B → A`, điều khiển `ce_n`, cách ly/`z`, `x`/`z` ở đầu vào, độ trễ mô phỏng và tranh chấp bus (nếu đưa vào test). **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Điều khiển: `dir = 1`, `ce_n = 19`
  - Nhóm A: `a1 = 2`, `a2 = 3`, `a3 = 4`, `a4 = 5`, `a5 = 6`, `a6 = 7`, `a7 = 8`, `a8 = 9`
  - Nhóm B: `b8 = 11`, `b7 = 12`, `b6 = 13`, `b5 = 14`, `b4 = 15`, `b3 = 16`, `b2 = 17`, `b1 = 18`
  - Nguồn: `GND = 10`, `VCC = 20` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `ce_n = 0, dir = 1` → `B = A` (truyền dữ liệu từ `A` sang `B`).
  - `ce_n = 0, dir = 0` → `A = B` (truyền dữ liệu từ `B` sang `A`).
  - `ce_n = 1` (bất kể `dir`) → cả `A` và `B` đều ở trạng thái cách ly `8'bzzzz_zzzz`.

## Test case

- **L245-010 (Truyền dữ liệu chiều `A → B` khi `ce_n = 0, dir = 1`):** Testbench lái bus `A` và thả nổi bus `B` (`8'bzzzz_zzzz`). Lần lượt đưa các mẫu `A = 8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'h80`. Mong đợi: `B` nhận đúng từng mẫu tương ứng `B === A` (6 checks).
- **L245-011 (Truyền dữ liệu chiều `B → A` khi `ce_n = 0, dir = 0`):** Testbench lái bus `B` và thả nổi bus `A` (`8'bzzzz_zzzz`). Lần lượt đưa các mẫu `B = 8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'h80`. Mong đợi: `A` nhận đúng từng mẫu tương ứng `A === B` (6 checks).
- **L245-012 (Chế độ cách ly High-Z khi `ce_n = 1`):** Testbench thả nổi cả `A` và `B`, đặt `ce_n = 1`. Đảo `dir = 0` rồi `dir = 1`. Sau đó thử lái `A = 8'hAA` và `B = 8'h55` độc lập từ bên ngoài. Mong đợi: cả hai bus không ảnh hưởng lẫn nhau; khi thả nổi, cả `A` và `B` đều bằng `8'bzzzz_zzzz` (dùng phép so sánh tuyệt đối `===`).
- **L245-020 (`x` và `z` ở đầu vào):**
  - Khi đang Enable chiều `A → B` (`ce_n = 0, dir = 1`), đưa giá trị `x` hoặc `z` vào từng bit trên `A` → kiểm tra bit tương ứng trên `B` phản ánh `x` / `z` theo đúng hành vi model Verilog (dùng `!==`).
  - Khi đang Disable (`ce_n = 1`), áp `x` hoặc `z` lên `dir` → mong đợi hai bus vẫn được cách ly ở `8'bzzzz_zzzz`.
- **L245-030 (Zero-delay):** Instance không đặt tham số delay; chuyển nhanh giữa `A → B` (`8'hAA`), cách ly (`ce_n = 1`) và `B → A` (`8'h55`), kiểm tra sau `1 ps` (`#0.001`). Mong đợi: cả hai bus đổi đúng giá trị và hướng truyền.
- **L245-040 (`tPLH` / `tPHL` truyền dữ liệu `A ↔ B`):** Giữ `ce_n = 0`. Đổi dữ liệu từ `8'h00 → 8'hFF` (`tPLH`) và `8'hFF → 8'h00` (`tPHL`) trên cả hai chiều `dir = 1` và `dir = 0`. Kiểm tra trước/sau mốc `8 ns` (typ) và `12 ns` (max) `± 0.1 ns`.
- **L245-041 (Output Enable & Output Disable):**
  - *Enable từ `ce_n = 1 → 0`:* `tPZL` (từ `z → 0`) tại `27 / 40 ns`; `tPZH` (từ `z → 1`) tại `25 / 40 ns`.
  - *Disable từ `ce_n = 0 → 1`:* `tPLZ` (từ `0 → z`) tại `15 / 25 ns`; `tPHZ` (từ `1 → z`) tại `15 / 28 ns`.
  - Kiểm tra trước/sau mốc `± 0.1 ns` bằng phép so sánh tuyệt đối `===` / `!==`.
- **L245-050 (Bắt lỗi đảo thứ tự bit `a1..a8` / `b1..b8` khi nối bus 8-bit):** Cho chạy dịch bit đơn (`8'b0000_0001` → `8'b1000_0000`) theo cả hai chiều `A → B` và `B → A`. Đảm bảo không bị đấu ngược thứ tự giữa nhóm A (chân 2→9) và nhóm B (chân 18→11).
- **L245-051 (Mô phỏng tranh chấp bus - tùy chọn):** Khi `ce_n = 0, dir = 1`, testbench cố tình lái ngược vào bus `B` giá trị khác với `A` (ví dụ `A = 8'h00`, `B = 8'hFF`). Mong đợi: xuất hiện `x` trên các bit bị xung đột để xác nhận logic `inout` phản ánh đúng va chạm bus thực tế.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map trong test plan khớp với chú thích chân RTL và mapping bus trong testbench.
- [ ] Pin map, điều kiện đo và 3 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS146B`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L245-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |
| L245-051 | PASS (ModelSim, tùy chọn) | 28/12/2026 | `sim\logs\tb_sn74ls245_typ.log`; `sim\logs\tb_sn74ls245_max.log` | a45b8bf0fd274826ac9235ac5adc566e46a0785d |

## Ghi chú

- Lưu ý trong testbench Verilog: khi đảo hướng `dir`, luôn thả nổi phía nhận về `8'bzzzz_zzzz` **trước** khi bật phía truyền đối diện để tránh tự tạo tranh chấp bus giả.
- Tên chân trên sơ đồ TI thường dùng `A1..A8`, `B1..B8`, `DIR` và `OE_n` (`ce_n`); cần giữ nhất quán tên port giữa file RTL, Testbench và Test plan này.
- Pin map đã được đối chiếu PASS giữa plan, chú thích chân RTL và mapping bus trong testbench: `dir` pin 1, `a1..a8` pin 2..9, `GND` pin 10, `b8..b1` pin 11..18, `ce_n` pin 19, `VCC` pin 20. Đây là kiểm tra tính nhất quán trong dự án; mục xác minh theo PDF TI vẫn để riêng.
- L245-020: trong ModelSim, `bufif1` đang hoạt động chuyển giá trị `z` ở đầu vào thành `x` ở đầu ra; testbench kiểm tra kết quả theo hành vi model như plan yêu cầu.
- ModelSim Intel FPGA Edition 2020.1: typical và maximum đều `88 checks`, `0 errors`; tất cả test ID, gồm test tranh chấp tùy chọn L245-051, PASS. Log: `sim\logs\tb_sn74ls245_typ.log` và `sim\logs\tb_sn74ls245_max.log`.