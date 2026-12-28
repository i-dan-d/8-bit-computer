# Test plan: `sn74ls86a` (4 cổng XOR 2 đầu vào)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS86A (TI, PDIP-14 / N package). Hàm logic: `Y = A XOR B` (logic dương).
- **Datasheet:** SDLS124 – December 1972 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *Đầu vào còn lại LOW:* `tPLH` typ `12 ns`, max `23 ns`; `tPHL` typ `10 ns`, max `17 ns`.
  - *Đầu vào còn lại HIGH:* `tPLH` typ `20 ns`, max `30 ns`; `tPHL` typ `13 ns`, max `22 ns`.
- **Phạm vi:** Hành vi logic 4 cổng XOR, `x` và `z`, độ trễ mô phỏng theo cả 2 trạng thái đầu vào còn lại (`LOW` / `HIGH`). **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Cổng 1: `a1 = 1`, `b1 = 2`, `y1 = 3`
  - Cổng 2: `a2 = 4`, `b2 = 5`, `y2 = 6`
  - Cổng 3: `a3 = 9`, `b3 = 10`, `y3 = 8`
  - Cổng 4: `a4 = 12`, `b4 = 13`, `y4 = 11`
  - `GND = 7`, `VCC = 14` (không có port trong model).
- **Bảng chức năng mỗi cổng:** `(A, B) = 00, 11` cho `Y = 0`; `01, 10` cho `Y = 1`. Cổng XOR không có giá trị kiểm soát (`x` hoặc `z` ở bất kỳ đầu vào nào đều cho `Y = x`).

## Test case

- **L86-010 (Bảng chân lý từng cổng):** Với mỗi cổng từ 1 đến 4, đặt `(A, B) = 00, 01, 10, 11`, các cổng khác giữ `(0, 0)`. Mong đợi: `Y = 0, 1, 1, 0` (16 checks). Bảng tra viết tay trong testbench (chỉ số `{a, b}`, mã `4'b0110`), không dùng biểu thức của model.
- **L86-011 (Duyệt cạn 256 vector):** 8 đầu vào đếm từ `0` đến `255`, kiểm tra cả 4 đầu ra mỗi vector (1024 checks). Mong đợi: mọi `Y` khớp `A ^ B`; log ghi số vector đúng `256/256` (đếm theo vector, không đếm theo cổng).
- **L86-020 (`x` và `z` ở đầu vào):** Áp lần lượt lên từng cổng, các cổng khác giữ `(0, 0)`. Vì XOR không có giá trị kiểm soát, mọi tổ hợp có chứa `x` hoặc `z` gồm `(0, x)`, `(x, 0)`, `(1, x)`, `(x, 1)`, `(x, x)`, `(0, z)`, `(z, 0)`, `(1, z)`, `(z, 1)`, `(z, z)` đều phải cho `Y = x`. Dùng phép so sánh tuyệt đối `!==`.
- **L86-030 (Zero-delay):** Instance không đặt tham số delay; đổi `(0, 0)` thành `(1, 0)` rồi ngược lại, kiểm tra cả 4 cổng sau `1 ps` (`#0.001`). Không để `#STEP` trong vòng kiểm tra. Mong đợi: cả 4 đầu ra `Y` đều đổi đúng.
- **L86-040 (`tPLH` khi đầu vào còn lại LOW):** Giữ `B = 0`, đổi `A` từ `0 → 1` (`Y` chuyển `0 → 1`). Kiểm tra tại `t0 + 12 ns - 0.1 ns` (`Y` còn `0`) và `t0 + 12 ns + 0.1 ns` (`Y` lên `1`). Lặp 4 cổng, sau đó chạy lại với `23 ns` (max).
- **L86-041 (`tPHL` khi đầu vào còn lại LOW):** Giữ `B = 0`, đổi `A` từ `1 → 0` (`Y` chuyển `1 → 0`). Kiểm tra tại `t0 + 10 ns - 0.1 ns` (`Y` còn `1`) và `t0 + 10 ns + 0.1 ns` (`Y` xuống `0`). Lặp 4 cổng, sau đó chạy lại với `17 ns` (max).
- **L86-042 (`tPLH` khi đầu vào còn lại HIGH):** Giữ `B = 1`, đổi `A` từ `1 → 0` (`Y` chuyển `0 → 1`). Kiểm tra tại `t0 + 20 ns - 0.1 ns` (`Y` còn `0`) và `t0 + 20 ns + 0.1 ns` (`Y` lên `1`). Lặp 4 cổng, sau đó chạy lại với `30 ns` (max).
- **L86-043 (`tPHL` khi đầu vào còn lại HIGH):** Giữ `B = 1`, đổi `A` từ `0 → 1` (`Y` chuyển `1 → 0`). Kiểm tra tại `t0 + 13 ns - 0.1 ns` (`Y` còn `1`) và `t0 + 13 ns + 0.1 ns` (`Y` xuống `0`). Lặp 4 cổng, sau đó chạy lại với `22 ns` (max).
- **L86-044 (Xung hẹp):** Đưa xung đầu vào rộng `5 ns` (ngắn hơn cả `tPLH` và `tPHL` typ) làm đầu vào quay lại trạng thái cũ trước khi hết thời gian trễ. Mong đợi: `Y` không đổi (độ trễ quán tính). Thử cả 2 chiều: xung cao trên `a` khi `(0, 0)`, và xung thấp trên `a` khi `(1, 0)`.
- **L86-050 (XOR làm cổng đảo điều khiển / ứng dụng trong ALU):** Đặt `B = 4'b1111` (tương đương tín hiệu `SUB` trong bộ cộng/trừ máy tính 8-bit) và đưa `A = 4'b1010` → mong đợi `Y = 4'b0101` (đảo bit); đặt `B = 4'b0000` và `A = 4'b1010` → mong đợi `Y = 4'b1010` (giữ nguyên). Đồng thời bắt được lỗi nối nhầm thứ tự cổng.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map, điều kiện đo và 2 bộ giá trị timing (`LOW` / `HIGH`) đã đối chiếu với PDF của TI (`SDLS124`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L86-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-042 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-043 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-044 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |
| L86-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls86_typ.log`; `sim\logs\tb_sn74ls86_max.log` | 80693daf8683059d590a98639d1477ba2ee3f194 |

## Ghi chú

- Testbench dùng cấu trúc self-checking tương tự `sn74ls02`, bảng tra XOR `4'b0110`, và kiểm tra mọi tổ hợp `x`/`z` đều cho `Y=x`.
- Model `sn74ls86` áp dụng một cặp delay chung cho mỗi instance. Testbench dùng hai instance timing riêng để kiểm tra đúng bộ giá trị của trường hợp đầu vào còn lại LOW và HIGH; model RTL không tự thay đổi delay theo trạng thái đầu vào còn lại.
- Chạy bằng ModelSim Intel FPGA Edition 2020.1: typical (LOW `12/10 ns`, HIGH `20/13 ns`) và maximum (LOW `23/17 ns`, HIGH `30/22 ns`) đều PASS, mỗi profile `1152 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls86_typ.log` và `sim\logs\tb_sn74ls86_max.log`.
- Các cổng thừa trong phần cứng: đầu vào phải nối cố định lên `VCC` hoặc `GND` (không nằm trong mô phỏng).