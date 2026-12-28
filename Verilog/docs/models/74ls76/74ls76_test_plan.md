# Test plan: `sn74ls76a` (2 flip-flop JK kích cạnh xuống, có Preset/Clear)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** mô phỏng PASS (ModelSim)

## Thông tin chung

- **Linh kiện:** SN74LS76A (TI, PDIP-16).
- **Chức năng / hàm logic:** 2 flip-flop JK kích cạnh xuống (`negedge C`), mỗi flip-flop có Preset (`S_n`) và Clear (`R_n`) bất đồng bộ tích cực mức thấp. Khi cả `S_n` và `R_n` cùng tích cực (`0`), đầu ra trong model là `x`.
- **Datasheet:** SDLS121 – December 1983 – Revised March 1988.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 2 kΩ`, `CL = 15 pF`): `tPLH` typ `15 ns`, max `20 ns`; `tPHL` typ `15 ns`, max `20 ns`.
- **Phạm vi:** Hành vi JK theo cạnh xuống, Preset/Clear bất đồng bộ, trạng thái không hợp lệ (`S_n=0, R_n=0`), `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - FF1: `C1 = 1`, `S_n1 = 2`, `R_n1 = 3`, `J1 = 4`, `K1 = 16` → `Q1 = 15`, `Q_n1 = 14`
  - FF2: `C2 = 6`, `S_n2 = 7`, `R_n2 = 8`, `J2 = 9`, `K2 = 12` → `Q2 = 11`, `Q_n2 = 10`
  - `VCC=5`, `GND=13`:
- **Bảng chức năng mỗi flip-flop:**
  - `S_n=0, R_n=1` → `Q=1, Q_n=0` (Preset bất đồng bộ).
  - `S_n=1, R_n=0` → `Q=0, Q_n=1` (Clear bất đồng bộ).
  - `S_n=0, R_n=0` → `Q=x, Q_n=x` (trạng thái không hợp lệ trong model).
  - `S_n=1, R_n=1`, tại cạnh xuống `C` (`1 → 0`):
    - `(J, K) = (0, 0)` → giữ nguyên `Q, Q_n` (Hold).
    - `(J, K) = (0, 1)` → `Q=0, Q_n=1` (Reset).
    - `(J, K) = (1, 0)` → `Q=1, Q_n=0` (Set).
    - `(J, K) = (1, 1)` → đảo trạng thái `Q, Q_n` (Toggle).

## Test case

- **L76-010 (Preset và Clear bất đồng bộ):** Giữ `C` cố định, lần lượt kích `S_n=0, R_n=1` (`Q=1, Q_n=0`) rồi `S_n=1, R_n=0` (`Q=0, Q_n=1`) khi `(J, K)` mang các giá trị khác nhau. Lặp cho cả FF1 và FF2, xác nhận FF còn lại không bị ảnh hưởng.
- **L76-011 (Bảng chức năng JK tại cạnh xuống `C`):** Giữ `S_n=1, R_n=1`. Lần lượt thử đủ 4 chế độ trên cả FF1 và FF2:
  - Set: `(J, K) = (1, 0)` → sau cạnh xuống `C`, `Q=1, Q_n=0`.
  - Hold: `(J, K) = (0, 0)` → giữ nguyên `Q=1, Q_n=0`.
  - Reset: `(J, K) = (0, 1)` → `Q=0, Q_n=1`.
  - Toggle: `(J, K) = (1, 1)` → đảo liên tiếp 2 cạnh xuống `C` (`0 → 1 → 0`).
- **L76-012 (Xác nhận không chốt ở cạnh lên và mức ổn định):** Giữ `S_n=1, R_n=1`, đặt `(J, K) = (1, 1)`. Tạo cạnh lên `C` (`0 → 1`) và thay đổi `J, K` khi `C` đang giữ mức `1` hoặc `0`. Mong đợi: `Q, Q_n` không thay đổi.
- **L76-020 (Trạng thái không hợp lệ và `x`/`z`):**
  - Đặt `S_n=0, R_n=0` → mong đợi `Q=x, Q_n=x` (dùng so sánh tuyệt đối `!==`).
  - Nhả về `S_n=1, R_n=1` rồi kích `S_n=1, R_n=0` để xác nhận mạch thoát khỏi `x` về trạng thái xác định (`Q=0, Q_n=1`).
  - Áp `x` hoặc `z` vào `J, K` khi `S_n=1, R_n=1` và tạo cạnh xuống `C` → kiểm tra không gây ảnh hưởng sang FF còn lại.
- **L76-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện Clear, Set và Toggle trên cả 2 FF, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `Q` và `Q_n` đã đổi đúng trạng thái.
- **L76-040 (`tPLH` / `tPHL` typ và max từ `C`):** Từ cạnh xuống `C` (`t0`), kiểm tra tại `t0 + 15 ns - 0.1 ns` (`Q` còn giá trị cũ) và tại `t0 + 15 ns + 0.1 ns` (`Q` đổi sang giá trị mới). Lặp cho cả 2 FF, sau đó chạy lại với `20 ns` (max).
- **L76-041 (`tPLH` / `tPHL` từ `S_n`, `R_n`):** Kiểm tra độ trễ khi kéo `S_n` xuống `0` (Preset) và `R_n` xuống `0` (Clear) tại trước/sau mốc `15 ns` (typ) và `20 ns` (max) `± 0.1 ns`.
- **L76-050 (Kiểm tra độc lập 2 FF / Chia tần số):** Cho `J1=K1=1, S_n1=R_n1=1` để chia đôi tần số `C1`, còn FF2 giữ ở chế độ Hold (`J2=K2=0`) hoặc Reset ngược lại. Mong đợi: FF1 đảo trạng thái đều theo mỗi cạnh xuống `C1` trong khi FF2 không bị nhiễu.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map đầy đủ (bao gồm `VCC`/`GND`), mã datasheet và giá trị timing đã đối chiếu với PDF của TI (`SDLS121`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L76-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |
| L76-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls76_typ.log`; `sim\logs\tb_sn74ls76_max.log` | 2eb5767f5c3a5ba865b3cd9ff639d586b55ffcfa |

## Ghi chú

- Chạy bằng ModelSim Intel FPGA Edition 2020.1: timing typical (`tPLH=15 ns`, `tPHL=15 ns`) và max (`20 ns`, `20 ns`) đều PASS, tổng cộng `296 checks`, `0 errors`. Log lưu tại `sim\logs\tb_sn74ls76_typ.log` và `sim\logs\tb_sn74ls76_max.log`.
- Cần cập nhật lại comment số chân vật lý trong file RTL `sn74ls76a.v` cho khớp với bảng pin map trên.
- Khi test `L76-020` có giá trị `x`, bắt buộc dùng toán tử so sánh tuyệt đối (`!==` hoặc `===`) trong testbench.