# Test plan: `sn74ls157` (4 bộ chọn 2-đến-1 dùng chung `s`)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS157 (TI, PDIP-16 / N package).
- **Chức năng / hàm logic:** 4 bộ chọn 2-đến-1 (Quadruple 2-line to 1-line data selector/multiplexer) dùng chung chân chọn `s` và chân cho phép tích cực mức thấp `e_n`. Khi `e_n = 0`: `s = 0` chọn nhóm `a` (`z = a`), `s = 1` chọn nhóm `b` (`z = b`). Khi `e_n = 1`: buộc cả 4 đầu ra về `0`.
- **Datasheet:** SDLS058 – March 1974 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *Data (`A`/`B`) → `Y`:* `tPLH` typ `9 ns`, max `14 ns`; `tPHL` typ `9 ns`, max `14 ns`.
  - *Strobe (`G` / `e_n`) → `Y`:* `tPLH` typ `13 ns`, max `20 ns`; `tPHL` typ `14 ns`, max `21 ns`.
  - *Select (`A/B` / `s`) → `Y`:* `tPLH` typ `15 ns`, max `23 ns`; `tPHL` typ `18 ns`, max `27 ns`.
- **Phạm vi:** Chọn dữ liệu trên cả 4 kênh, enable tích cực thấp (`e_n`), `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Điều khiển chung: `s = 1`, `e_n = 15`
  - Kênh 1: `a1 = 2`, `b1 = 3`, `za = 4`
  - Kênh 2: `a2 = 5`, `b2 = 6`, `zb = 7`
  - Kênh 3: `a3 = 11`, `b3 = 10`, `zc = 9`
  - Kênh 4: `a4 = 14`, `b4 = 13`, `zd = 12`
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng mỗi kênh:**
  - `e_n = 1` → `z = 0` (không phụ thuộc `s`, `a`, `b`).
  - `e_n = 0, s = 0` → `z = a` (không phụ thuộc `b`).
  - `e_n = 0, s = 1` → `z = b` (không phụ thuộc `a`).

## Test case

- **L157-010 (Chọn dữ liệu nhóm A khi `e_n = 0, s = 0`):** Cố định `b = 4'b0000`, đưa `a` qua `4'b0000`, `4'b1111`, `4'b1010`, `4'b0101`. Sau đó đảo `b = 4'b1111` và giữ `a = 4'b1010` để xác nhận kênh `b` không ảnh hưởng. Mong đợi: `{zd, zc, zb, za}` luôn bằng `a`.
- **L157-011 (Chọn dữ liệu nhóm B khi `e_n = 0, s = 1`):** Cố định `a = 4'b0000`, đưa `b` qua `4'b0000`, `4'b1111`, `4'b1010`, `4'b0101`. Sau đó đảo `a = 4'b1111` và giữ `b = 4'b0101` để xác nhận kênh `a` không ảnh hưởng. Mong đợi: `{zd, zc, zb, za}` luôn bằng `b`.
- **L157-012 (Chế độ Disable khi `e_n = 1`):** Đặt `e_n = 1`. Quét đồng thời `s = 0/1`, `a = 4'b1111, 4'b1010`, `b = 4'b1111, 4'b0101`. Mong đợi: `{zd, zc, zb, za}` luôn bằng `4'b0000`.
- **L157-020 (`x` và `z` ở đầu vào):**
  - Khi đang Disable (`e_n = 1`), áp `x` và `z` lần lượt lên `s`, `a`, `b` → mong đợi cả 4 đầu ra vẫn bằng `4'b0000` (giá trị kiểm soát của `e_n = 1`).
  - Khi đang Enable (`e_n = 0, s = 0`), áp `x` hoặc `z` vào đầu vào **không được chọn** (`b`) khi `a = 4'b1010` → mong đợi đầu ra vẫn giữ xác định `4'b1010`. Áp `x` hoặc `z` vào đầu vào **được chọn** (`a`) → mong đợi đầu ra tương ứng là `x` (dùng phép so sánh tuyệt đối `!==`).
  - Lặp tương tự khi `e_n = 0, s = 1` (đổi vai trò `a` và `b`).
- **L157-030 (Zero-delay):** Instance không đặt tham số delay; giữ `a = 4'b1010`, `b = 4'b0101`, `e_n = 0`; đảo `s` từ `0 → 1 → 0` rồi kéo `e_n` lên `1`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `{zd, zc, zb, za}` đã đổi đúng trạng thái.
- **L157-040 (`tPLH` / `tPHL` từ Data `A`/`B` → `Y`):** Giữ `e_n = 0`, đổi dữ liệu trên kênh đang được chọn (`a` khi `s=0`, `b` khi `s=1`). Kiểm tra tại trước/sau mốc `± 0.1 ns` cho cả typ và max: `tPLH = 9 / 14 ns`, `tPHL = 9 / 14 ns`.
- **L157-041 (`tPLH` / `tPHL` từ Strobe `e_n` → `Y`):** Giữ `s = 0`, `a = 4'b1111`, kéo `e_n` từ `1 → 0` (`tPLH`) và `0 → 1` (`tPHL`). Kiểm tra tại trước/sau mốc `± 0.1 ns` cho cả typ và max: `tPLH = 13 / 20 ns`, `tPHL = 14 / 21 ns`.
- **L157-042 (`tPLH` / `tPHL` từ Select `s` → `Y`):** Giữ `e_n = 0`, `a = 4'b0000`, `b = 4'b1111`. Đổi `s` từ `0 → 1` (`tPLH`) và `1 → 0` (`tPHL`). Kiểm tra tại trước/sau mốc `± 0.1 ns` cho cả typ và max: `tPLH = 15 / 23 ns`, `tPHL = 18 / 27 ns`.
- **L157-050 (Kiểm tra độc lập 4 kênh / Bắt lỗi đảo chân kênh 3–4):** Đặt `e_n = 0`, `a = 4'b1100`, `b = 4'b0011`. Khi `s = 0` mong đợi `4'b1100`; khi `s = 1` mong đợi `4'b0011` — giúp bắt ngay lỗi đấu chéo hoặc ngược thứ tự chân `a3/b3/zc` và `a4/b4/zd` ở cạnh phải vỏ PDIP-16.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map trong plan đầy đủ và khớp chú thích chân/port trong RTL, gồm `GND=8`, `VCC=16`.
- [ ] Điều kiện đo và 3 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS058`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L157-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-042 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |
| L157-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls157_typ.log`; `sim\logs\tb_sn74ls157_max.log` | 87c9056a97927ebc8dc1ba7bb9863ca06171fee3 |

## Ghi chú

- Tên chân trên sơ đồ TI thường dùng `A/B` (`s`), `G` (`e_n`), `1A..4A` (`a1..a4`), `1B..4B` (`b1..b4`) và `1Y..4Y` (`za..zd`); cần giữ nhất quán tên port giữa file RTL, Testbench và Test plan này.
- RTL model tách delay trong `specify` cho Data, Strobe (`e_n`) và Select (`s`); các tham số `T_PLH`/`T_PHL` chung cũ vẫn là giá trị mặc định tương thích.
- Dữ liệu `z` ở đầu vào đang được chọn được chuyển thành `x`, theo yêu cầu của L157-020; dữ liệu `z` ở đầu vào không được chọn vẫn không ảnh hưởng đầu ra.
- Chạy bằng ModelSim Intel FPGA Edition 2020.1: Data (`9/9`, `14/14 ns`), Strobe (`13/14`, `20/21 ns`) và Select (`15/18`, `23/27 ns`) ở typical/max đều PASS, mỗi profile `62 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls157_typ.log` và `sim\logs\tb_sn74ls157_max.log`.