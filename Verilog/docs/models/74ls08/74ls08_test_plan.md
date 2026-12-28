# Test plan: `sn74ls08` (4 cổng AND 2 đầu vào)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS08 (TI, PDIP-14). Hàm logic: `Y = A AND B`.
- **Datasheet:** SDLS033 – December 1983 – Revised March 1988.
- **Timing:** `tPLH` typ `17.5 ns`, max `27 ns`; `tPHL` typ `12 ns`, max `19 ns`. Điều kiện đo: *(cần đối chiếu `VCC`, nhiệt độ, `RL`, `CL` trong PDF của TI)*.
- **Phạm vi:** Hành vi logic 4 cổng AND, `x` và `z`, độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Cổng 1: `a1 = 1`, `b1 = 2`, `y1 = 3`
  - Cổng 2: `a2 = 4`, `b2 = 5`, `y2 = 6`
  - Cổng 3: `a3 = 9`, `b3 = 10`, `y3 = 8`
  - Cổng 4: `a4 = 12`, `b4 = 13`, `y4 = 11`
  - `GND = 7`, `VCC = 14` (không có port trong model).
- **Bảng chức năng mỗi cổng:** `(A, B) = 11` cho `Y = 1`; `00, 01, 10` cho `Y = 0`. Giá trị kiểm soát của AND là `0` (bất kỳ đầu vào nào bằng `0` thì đầu ra luôn bằng `0`).

## Test case

- **L08-010 (Bảng chân lý từng cổng):** Với mỗi cổng từ 1 đến 4, đặt `(A, B) = 00, 01, 10, 11`, các cổng khác giữ `(0, 0)`. Mong đợi: `Y = 0, 0, 0, 1` (16 checks). Bảng tra viết tay trong testbench (chỉ số `{a, b}`, mã `4'b1000`), không dùng biểu thức của model.
- **L08-011 (Duyệt cạn 256 vector):** 8 đầu vào đếm từ `0` đến `255`, kiểm tra cả 4 đầu ra mỗi vector (1024 checks). Mong đợi: mọi `Y` khớp `A & B`; log ghi số vector đúng `256/256` (đếm theo vector, không đếm theo cổng).
- **L08-020 (`x` và `z` ở đầu vào):** Áp lần lượt lên từng cổng, các cổng khác giữ `(0, 0)`. Vì giá trị kiểm soát là `0`, nên `(0, x)`, `(x, 0)`, `(0, z)`, `(z, 0)` cho `Y = 0`; còn `(1, x)`, `(x, 1)`, `(x, x)`, `(1, z)`, `(z, 1)`, `(z, z)` cho `Y = x`. Dùng phép so sánh tuyệt đối `!==`.
- **L08-030 (Zero-delay):** Instance không đặt tham số delay; đổi `(1, 1)` thành `(0, 1)` rồi ngược lại, kiểm tra cả 4 cổng sau `1 ps` (`#0.001`). Không để `#STEP` trong vòng kiểm tra. Mong đợi: cả 4 đầu ra `Y` đều đổi đúng.
- **L08-040 (`tPLH`):** `Y` chuyển `0` lên `1` khi `(0, 1)` đổi thành `(1, 1)`. Kiểm tra tại `t0 + 17.5 ns - 0.1 ns` (`Y` còn `0`) và tại `t0 + 17.5 ns + 0.1 ns` (`Y` là `1`). Lặp 4 cổng, sau đó chạy lại với `27 ns` (max).
- **L08-041 (`tPHL`):** `Y` chuyển `1` xuống `0` khi `(1, 1)` đổi thành `(0, 1)`. Kiểm tra tại `t0 + 12 ns - 0.1 ns` (`Y` còn `1`) và tại `t0 + 12 ns + 0.1 ns` (`Y` là `0`). Lặp 4 cổng, sau đó chạy lại với `19 ns` (max).
- **L08-042 (Xung hẹp):** Đưa xung đầu vào rộng `5 ns` (ngắn hơn cả `tPLH` và `tPHL` typ) làm đầu vào quay lại trạng thái cũ trước khi hết thời gian trễ. Mong đợi: `Y` không đổi (độ trễ quán tính). Thử cả 2 chiều: xung cao trên `a` khi `(0, 1)`, và xung thấp trên `a` khi `(1, 1)`.
- **L08-050 (Kiểm tra độc lập / Bắt lỗi nối nhầm chân):** Cấp đồng thời 4 trạng thái khác nhau vào 4 cổng (ví dụ `a = 4'b1100`, `b = 4'b1010` → mong đợi `y = 4'b1000`), sau đó đảo lại (`a = 4'b0110`, `b = 4'b1101` → mong đợi `y = 4'b0100`). Đảm bảo không cổng nào bị đấu chéo ngõ ra hoặc gán nhầm cặp chân `a, b`.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map, điều kiện đo và giá trị timing đã đối chiếu với PDF của TI (`SDLS033`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L08-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-042 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |
| L08-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls08_typ.log`; `sim\logs\tb_sn74ls08_max.log` | a888c0b19e3bc74aa87e30b3e67cdbfc44748827 |

## Ghi chú

- Chạy bằng ModelSim Intel FPGA Edition 2020.1: timing typical (`tPLH=17.5 ns`, `tPHL=12 ns`) và max (`27 ns`, `19 ns`) đều PASS, tổng cộng `1248 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls08_typ.log` và `sim\logs\tb_sn74ls08_max.log`.
- Khuôn testbench dùng lại từ `sn74ls02`: đổi bảng tra thành `4'b1000`, giá trị kiểm soát từ `1` sang `0`, cập nhật pin map và cặp delay `tPLH = 17.5/27 ns`, `tPHL = 12/19 ns`.
- Các cổng thừa trong phần cứng: đầu vào phải nối cố định lên `VCC` hoặc `GND` (không nằm trong mô phỏng).