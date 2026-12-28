# Test plan: `sn74ls283` (Bộ cộng nhị phân đầy đủ 4 bit, look-ahead carry)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** SN74LS283 (TI, PDIP-16 / N package).
- **Chức năng / hàm logic:** Bộ cộng nhị phân đầy đủ 4 bit có mạch look-ahead carry (4-bit binary full adder with fast carry). Cộng hai toán hạng `A = {a4, a3, a2, a1}`, `B = {b4, b3, b2, b1}` và carry-in `c0`, cho tổng `S = {s4, s3, s2, s1}` và carry-out `c4`: `{c4, s4, s3, s2, s1} = A + B + c0`.
- **Datasheet:** SDLS095A – October 1976 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`):
  - *`c0` → Any `s`:* `tPLH` typ `16 ns`, max `24 ns`; `tPHL` typ `15 ns`, max `24 ns`.
  - *`A_i`/`B_i` → `s_i`:* `tPLH` typ `15 ns`, max `24 ns`; `tPHL` typ `15 ns`, max `24 ns`.
  - *`c0` → `c4`:* `tPLH` typ `11 ns`, max `17 ns`; `tPHL` typ `11 ns`, max `22 ns`.
  - *`A_i`/`B_i` → `c4`:* `tPLH` typ `11 ns`, max `17 ns`; `tPHL` typ `12 ns`, max `17 ns`.
- **Phạm vi:** Kết quả cộng `{c4, s[4:1]}` cho mọi tổ hợp đầu vào, `x`/`z` và độ trễ mô phỏng theo đường truyền. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Toán hạng A: `a1 = 5` (LSB), `a2 = 3`, `a3 = 14`, `a4 = 12` (MSB)
  - Toán hạng B: `b1 = 6` (LSB), `b2 = 2`, `b3 = 15`, `b4 = 11` (MSB)
  - Tổng S: `s1 = 4` (LSB), `s2 = 1`, `s3 = 13`, `s4 = 10` (MSB)
  - Carry: `c0 = 7` (carry-in), `c4 = 9` (carry-out)
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - Phép cộng số học không dấu 4 bit: `{c4, S} = A + B + c0` (miền giá trị đầu ra từ `0` đến `31`, tức `5'b0_0000` đến `5'b1_1111`).

## Test case

- **L283-010 (Các trường hợp biên cơ bản):** Kiểm tra trực tiếp các phép cộng tiêu biểu (dùng giá trị mong đợi tính tay trong testbench):
  - `0 + 0 + 0 = 5'd0` (`c4 = 0, S = 4'b0000`)
  - `0 + 0 + 1 = 5'd1` (`c4 = 0, S = 4'b0001`)
  - `15 + 0 + 0 = 5'd15` (`c4 = 0, S = 4'b1111`)
  - `15 + 0 + 1 = 5'd16` (`c4 = 1, S = 4'b0000` — test lan truyền nhớ `c0 → c4`)
  - `15 + 15 + 0 = 5'd30` (`c4 = 1, S = 4'b1110`)
  - `15 + 15 + 1 = 5'd31` (`c4 = 1, S = 4'b1111`)
- **L283-011 (Duyệt cạn 512 vector):** Quét toàn bộ 9 đầu vào `{c0, A, B}` từ `0` đến `511`, kiểm tra `{c4, s4, s3, s2, s1}` khớp với `A + B + c0` mỗi vector (512 checks). Log ghi số vector đúng `512/512`.
- **L283-020 (`x` và `z` ở đầu vào):** Lần lượt áp `x` và `z` vào `c0`, một bit của `A` (ví dụ `a1`) và một bit của `B` (ví dụ `b4`). Mong đợi: đầu ra bị ảnh hưởng trả về `x` (dùng phép so sánh tuyệt đối `!==`).
- **L283-030 (Zero-delay):** Instance không đặt tham số delay; chuyển nhanh giữa `4'h0 + 4'h0 + 0`, `4'hF + 4'h0 + 1` và `4'hA + 4'h5 + 1`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `{c4, S}` đổi đúng giá trị.
- **L283-040 (`tPLH` / `tPHL` từ `c0` → `s` và `c0` → `c4`):** Giữ `A = 4'b1111, B = 4'b0000` (để `c0` lan truyền thẳng qua cả 4 bit đến `s4` và `c4`). Đảo `c0` từ `0 → 1` và `1 → 0`, kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - `c0 → s`: `tPLH = 16 / 24 ns`, `tPHL = 15 / 24 ns`.
  - `c0 → c4`: `tPLH = 11 / 17 ns`, `tPHL = 11 / 22 ns`.
- **L283-041 (`tPLH` / `tPHL` từ `A_i`/`B_i` → `s_i` và `c4`):** Kiểm tra tại trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - `A_i/B_i → s_i`: `tPLH = 15 / 24 ns`, `tPHL = 15 / 24 ns`.
  - `A_i/B_i → c4`: `tPLH = 11 / 17 ns`, `tPHL = 12 / 17 ns`.
- **L283-050 (Kiểm tra trọng số bit / Bắt lỗi đảo chân `a/b/s`):** Cộng từng bit đơn lẻ `A = 4'b0001, 4'b0010, 4'b0100, 4'b1000` với `B = 0, c0 = 0`, và đảo vai trò cho `B`. Đảm bảo không bị đấu chéo giữa các nhóm chân trên vỏ PDIP-16 (do `s1..s4`, `a1..a4`, `b1..b4` không xếp liền mạch theo thứ tự 1→4).
- **L283-051 (Kiểm tra lan truyền nhớ từng tầng / Ripple test):** Đặt `A = 4'b1111, B = 4'b0001, c0 = 0` (`→ 5'b1_0000`), `A = 4'b0101, B = 4'b1010, c0 = 1` (`→ 5'b1_0000`) và `A = 4'b1010, B = 4'b0101, c0 = 0` (`→ 5'b0_1111`).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map đã đối chiếu giữa test plan, tên port RTL và mapping vector trong testbench.
- [ ] Pin map, điều kiện đo và 4 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS095A`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L283-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-011 | PASS (ModelSim, 512/512 vectors) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |
| L283-051 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls283_typ.log`; `sim\logs\tb_sn74ls283_max.log` | 805a400a98f2dbd4ec826917983f45fff20e109c |

## Ghi chú

- Lưu ý trong máy tính 8-bit Ben Eater: ghép nối 2 con `SN74LS283` thành ALU 8 bit bằng cách nối chân `c4` (chân 9) của IC thấp sang chân `c0` (chân 7) của IC cao.
- Do trên vỏ PDIP-16 các chân `a`, `b`, `s` xếp xen kẽ không liền kề (`s2=1, b2=2, a2=3, s1=4, a1=5, b1=6`), cần đặc biệt đối chiếu kỹ pin map khi viết testbench và khi vẽ sơ đồ KiCad.
- Pin map đã được đối chiếu PASS giữa plan, tên port RTL và mapping testbench: `s2=1`, `b2=2`, `a2=3`, `s1=4`, `a1=5`, `b1=6`, `c0=7`, `GND=8`, `c4=9`, `s4=10`, `b4=11`, `a4=12`, `s3=13`, `a3=14`, `b3=15`, `VCC=16`. Việc xác minh độc lập theo PDF TI vẫn chưa thực hiện.
- ModelSim Intel FPGA Edition 2020.1: typical và maximum đều `562 checks`, `0 errors`; L283-011 đã duyệt đủ `512/512` vector ở cả hai profile. Log: `sim\logs\tb_sn74ls283_typ.log` và `sim\logs\tb_sn74ls283_max.log`.
- L283-041 kiểm tra riêng trạng thái trung gian khi đường `A_i/B_i → c4` ngắn hơn đường `A_i/B_i → s_i`; điều này giữ nguyên các tiêu chí delay của plan và phản ánh độ trễ riêng trên từng đường ra.