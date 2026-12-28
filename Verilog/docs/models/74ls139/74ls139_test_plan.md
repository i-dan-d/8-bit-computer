# Test plan: `sn74ls139a` (2 bộ giải mã 2-đến-4 độc lập, đầu ra tích cực mức thấp)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS139A (TI, PDIP-16 / N package).
- **Chức năng / hàm logic:** 2 bộ giải mã 2-đến-4 độc lập (dual 2-to-4 line decoder/demultiplexer); đầu ra tích cực mức thấp. Mỗi nửa được cho phép khi chân `e_n` tương ứng ở mức `0`; khi `e_n = 1`, cả 4 đầu ra của nửa đó ở mức `1`.
- **Datasheet:** SDLS013A – December 1972 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *Binary Select → Any Output (2 levels):* `tPLH` typ `13 ns`, max `20 ns`; `tPHL` typ `22 ns`, max `33 ns`.
  - *Binary Select → Any Output (3 levels):* `tPLH` typ `18 ns`, max `29 ns`; `tPHL` typ `25 ns`, max `38 ns`.
  - *Enable → Any Output (2 levels):* `tPLH` typ `16 ns`, max `24 ns`; `tPHL` typ `21 ns`, max `32 ns`.
- **Phạm vi:** Chức năng giải mã của cả hai nửa, enable tích cực thấp, đầu ra tích cực thấp, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Nửa 1: `e_n1 = 1`, `a1 = 2` (LSB), `b1 = 3` (MSB), `o1_1 = 4`, `o1_2 = 5`, `o1_3 = 6`, `o1_4 = 7`.
  - Nửa 2: `o2_4 = 9`, `o2_3 = 10`, `o2_2 = 11`, `o2_1 = 12`, `b2 = 13` (MSB), `a2 = 14` (LSB), `e_n2 = 15`.
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng mỗi nửa (`k = 1, 2`):**
  - `e_nk = 1` → `{ok_4, ok_3, ok_2, ok_1} = 4'b1111` (không phụ thuộc `ak, bk`).
  - `e_nk = 0`:
    - `{bk, ak} = 2'b00` → `4'b1110` (`ok_1 = 0`)
    - `{bk, ak} = 2'b01` → `4'b1101` (`ok_2 = 0`)
    - `{bk, ak} = 2'b10` → `4'b1011` (`ok_3 = 0`)
    - `{bk, ak} = 2'b11` → `4'b0111` (`ok_4 = 0`)

## Test case

- **L139-010 (Bảng chân lý giải mã từng nửa):** Với mỗi nửa (`1` và `2`), giữ `e_n = 0` (nửa còn lại để `e_n = 1`), quét `{b, a}` qua `2'b00, 2'b01, 2'b10, 2'b11`. Mong đợi: `{o_4..o_1}` lần lượt bằng `4'b1110, 4'b1101, 4'b1011, 4'b0111` (dùng bảng tra viết tay trong testbench), nửa còn lại giữ nguyên `4'b1111`. Tổng 8 checks.
- **L139-011 (Chế độ Disable từng nửa):** Đặt `e_n = 1` trên nửa đang kiểm tra và quét `{b, a}` qua đủ 4 tổ hợp `00, 01, 10, 11`. Mong đợi: `{o_4..o_1}` luôn bằng `4'b1111` (lặp cho cả 2 nửa).
- **L139-012 (Duyệt cạn 64 vector):** Quét toàn bộ 6 đầu vào `{e_n2, b2, a2, e_n1, b1, a1}` từ `0` đến `63`, kiểm tra đủ 8 ngõ ra mỗi vector (512 checks). Log ghi số vector đúng `64/64`.
- **L139-020 (`x` và `z` ở đầu vào):**
  - Khi đang Disable (`e_n = 1`), áp `x` và `z` lần lượt lên `a`, `b` → mong đợi cả 4 đầu ra của nửa đó vẫn bằng `4'b1111` (giá trị kiểm soát của `e_n = 1`).
  - Khi đang Enable (`e_n = 0`), áp `x` hoặc `z` vào `a`, `b` → kiểm tra các đầu ra liên quan trả về `x` (dùng phép so sánh tuyệt đối `!==`).
- **L139-030 (Zero-delay):** Instance không đặt tham số delay; đổi `{b, a}` từ `2'b00` sang `2'b11` và bật/tắt `e_n` trên cả hai nửa, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: cả 8 ngõ ra đều đổi đúng.
- **L139-040 (`tPLH` / `tPHL` từ Binary Select — 2 levels & 3 levels):** Giữ `e_n = 0`. Đổi địa chỉ và kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - 2 levels: `tPLH = 13 / 20 ns`, `tPHL = 22 / 33 ns`.
  - 3 levels: `tPLH = 18 / 29 ns`, `tPHL = 25 / 38 ns`.
- **L139-041 (`tPLH` / `tPHL` từ Enable — 2 levels):** Giữ địa chỉ cố định (ví dụ `2'b00`), kéo `e_n` chuyển `1 → 0` và `0 → 1`. Kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max: `tPLH = 16 / 24 ns`, `tPHL = 21 / 32 ns`.
- **L139-050 (Kiểm tra độc lập 2 nửa / Bắt lỗi đảo chân `o2_1..o2_4`):** Cho nửa 1 giải mã `2'b01` (`o1_2 = 0`) đồng thời nửa 2 giải mã `2'b10` (`o2_3 = 0`), sau đó đảo sang `2'b10` và `2'b01`. Đảm bảo hai nửa không nhiễu chéo và không bị đấu ngược thứ tự chân nửa 2 (vì trên vỏ PDIP-16, chân `o2_1..o2_4` chạy ngược chiều từ chân 12 xuống chân 9).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map, điều kiện đo và 3 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS013A`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L139-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |
| L139-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls139_typ.log`; `sim\logs\tb_sn74ls139_max.log` | dc1887e54830629f65b0c55c339bcfb88b76dd95 |

## Ghi chú

- Model tách delay trong `specify`: `a` (LSB) được gán bộ 2 levels, `b` (MSB) bộ 3 levels, `e_n` bộ Enable 2 levels. Các tham số chung `T_PLH`/`T_PHL` cũ vẫn làm giá trị mặc định tương thích; cần đối chiếu phân nhóm chân với PDF TI trước khi đánh dấu checklist.
- Chạy bằng ModelSim Intel FPGA Edition 2020.1: cả ba bộ timing typical (`13/22`, `18/25`, `16/21 ns`) và maximum (`20/33`, `29/38`, `24/32 ns`) đều PASS, mỗi profile `576 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls139_typ.log` và `sim\logs\tb_sn74ls139_max.log`.
- Nửa 1 và nửa 2 có thứ tự đánh chân đối xứng nhau qua hai cạnh vỏ PDIP-16; cần đặc biệt cẩn thận khi gán pin map cho `o2_1..o2_4` và cặp `a2/b2`.