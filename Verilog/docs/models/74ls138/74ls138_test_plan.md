# Test plan: `sn74ls138` (Bộ giải mã 3-đến-8, đầu ra tích cực mức thấp)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS138 (TI, PDIP-16 / N package).
- **Chức năng / hàm logic:** Bộ giải mã 3-đến-8 (3-to-8 line decoder/demultiplexer); đầu ra tích cực mức thấp (`o_n1`..`o_n8`). Cho phép khi `e3 = 1`, `e_n1 = 0` và `e_n2 = 0`; khi bị vô hiệu hóa, mọi đầu ra đều ở mức `1`.
- **Datasheet:** SDLS014 – December 1972 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *Binary Select → Any Output (2 levels):* `tPLH` typ `11 ns`, max `20 ns`; `tPHL` typ `18 ns`, max `41 ns`.
  - *Binary Select → Any Output (3 levels):* `tPLH` typ `21 ns`, max `27 ns`; `tPHL` typ `20 ns`, max `39 ns`.
  - *Enable → Any Output (2 levels):* `tPLH` typ `12 ns`, max `18 ns`; `tPHL` typ `20 ns`, max `32 ns`.
  - *Enable → Any Output (3 levels):* `tPLH` typ `14 ns`, max `26 ns`; `tPHL` typ `13 ns`, max `38 ns`.
- **Phạm vi:** Chức năng giải mã 3-đến-8, các ngõ cho phép (`e3`, `e_n1`, `e_n2`), đầu ra tích cực thấp, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Chọn địa chỉ: `a1 = 1` (LSB), `a2 = 2`, `a3 = 3` (MSB)
  - Cho phép: `e_n1 = 4`, `e_n2 = 5`, `e3 = 6`
  - Đầu ra (tích cực thấp): `o_n1 = 15`, `o_n2 = 14`, `o_n3 = 13`, `o_n4 = 12`, `o_n5 = 11`, `o_n6 = 10`, `o_n7 = 9`, `o_n8 = 7`
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `e3 = 0` hoặc `e_n1 = 1` hoặc `e_n2 = 1` → `{o_n8..o_n1} = 8'b1111_1111` (không phụ thuộc `a1..a3`).
  - `e3 = 1`, `e_n1 = 0`, `e_n2 = 0` → ngõ ra `o_n(k)` tương ứng với giá trị `{a3, a2, a1} + 1` ở mức `0`, 7 ngõ ra còn lại ở mức `1` (ví dụ `{a3, a2, a1} = 3'b000` → `o_n1 = 0`; `3'b111` → `o_n8 = 0`).

## Test case

- **L138-010 (Bảng chân lý giải mã khi Enable):** Giữ `e3 = 1, e_n1 = 0, e_n2 = 0`. Lần lượt quét `{a3, a2, a1}` từ `3'b000` đến `3'b111` (8 checks). Mong đợi: đúng 1 ngõ ra `o_n1..o_n8` xuống `0`, 7 ngõ còn lại giữ `1` (dùng bảng tra viết tay one-hot đảo `8'b1111_1110`, `8'b1111_1101`, ..., `8'b0111_1111`).
- **L138-011 (Chế độ Disable — kiểm tra từng chân Enable):** Quét `{e3, e_n1, e_n2}` qua 7 tổ hợp còn lại khác `3'b100`, đồng thời thử với ít nhất 2 địa chỉ khác nhau (`3'b000` và `3'b101`). Mong đợi: mọi đầu ra `{o_n8..o_n1}` luôn bằng `8'b1111_1111`.
- **L138-012 (Duyệt cạn 64 vector):** Quét toàn bộ 6 đầu vào `{e3, e_n1, e_n2, a3, a2, a1}` từ `0` đến `63`, kiểm tra đủ 8 ngõ ra mỗi vector (512 checks). Log ghi số vector đúng `64/64`.
- **L138-020 (`x` và `z` ở đầu vào):**
  - Khi đang bị Disable (ví dụ `e3 = 0, e_n1 = 0, e_n2 = 0`), áp `x` và `z` lần lượt lên `a1..a3`, `e_n1`, `e_n2` → mong đợi mọi đầu ra vẫn bằng `8'b1111_1111` (giá trị kiểm soát của Enable).
  - Khi đang Enable (`e3 = 1, e_n1 = 0, e_n2 = 0`), áp `x` hoặc `z` vào một đường địa chỉ (`a1`, `a2`, `a3`) → kiểm tra đầu ra liên quan cho `x` (dùng phép so sánh tuyệt đối `!==`).
- **L138-030 (Zero-delay):** Instance không đặt tham số delay; đổi địa chỉ từ `3'b000` sang `3'b111` và bật/tắt `e3`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `{o_n8..o_n1}` đã đổi đúng trạng thái.
- **L138-040 (`tPLH` / `tPHL` từ Binary Select — 2 levels & 3 levels):** Giữ Enable (`e3=1, e_n1=0, e_n2=0`). Đổi địa chỉ và kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - 2 levels: `tPLH = 11 / 20 ns`, `tPHL = 18 / 41 ns`.
  - 3 levels: `tPLH = 21 / 27 ns`, `tPHL = 20 / 39 ns`.
- **L138-041 (`tPLH` / `tPHL` từ Enable — 2 levels & 3 levels):** Giữ địa chỉ cố định (ví dụ `3'b000`), bật/tắt qua `e3` và `e_n1`/`e_n2`. Kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - 2 levels: `tPLH = 12 / 18 ns`, `tPHL = 20 / 32 ns`.
  - 3 levels: `tPLH = 14 / 26 ns`, `tPHL = 13 / 38 ns`.
- **L138-050 (Kiểm tra tách biệt / Bắt lỗi nối nhầm thứ tự `o_n1..o_n8`):** Chạy dịch bit địa chỉ tuần tự `0 → 7` và in waveform/log từng chân `o_n1` đến `o_n8` để xác nhận không bị đảo MSB/LSB giữa `a1`/`a3` hoặc đấu nhầm chân `o_n7` (chân 9) với `o_n8` (chân 7).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map, điều kiện đo và 4 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS014`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L138-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |
| L138-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls138_typ.log`; `sim\logs\tb_sn74ls138_max.log` | 159b92ccadeeceac2057cf695913a66a132aba15 |

## Ghi chú

- RTL model tách delay theo từng đường trong `specify`: `a1/a2` và `e3` dùng bộ 2 levels; `a3` và `e_n1/e_n2` dùng bộ 3 levels. Các tham số `T_PLH`/`T_PHL` chung cũ vẫn làm giá trị mặc định tương thích; tham số từng đường có thể override riêng.
- Chạy bằng ModelSim Intel FPGA Edition 2020.1: cả bốn bộ timing typical và maximum đều PASS, mỗi profile `603 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls138_typ.log` và `sim\logs\tb_sn74ls138_max.log`.
- Tên chân trên sơ đồ TI thường dùng `A, B, C` (`a1, a2, a3`), `G1, G2A_n, G2B_n` (`e3, e_n1, e_n2`) và `Y0..Y7` (`o_n1..o_n8`); cần giữ nhất quán tên port giữa file RTL, Testbench và Test plan này.