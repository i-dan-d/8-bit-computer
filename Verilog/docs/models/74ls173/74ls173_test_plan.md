# Test plan: `sn74ls173a` (Thanh ghi 4 bit kích cạnh lên, ngõ ra 3 trạng thái)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** SN74LS173A (TI, PDIP-16 / N package).
- **Chức năng / hàm logic:** Thanh ghi 4 bit kích cạnh lên (`posedge cp_clk`). Xóa bất đồng bộ tích cực mức cao (`mr = 1`). Nạp dữ liệu khi cả `e1_n` và `e2_n` cùng ở mức `0`. Ngõ ra 3 trạng thái (High-Z) được bật khi cả `oe1_n` và `oe2_n` cùng ở mức `0`.
- **Datasheet:** SDLS067A – October 1976 – Revised June 1999.
- **Timing** (`VCC = 5 V`, `TA = 25 °C`, `RL = 667 Ω`, `CL = 45 pF`; riêng `tPHZ`/`tPLZ` đo tại `CL = 5 pF`):
  - *`CLR` (`mr`) → `Q`:* `tPHL` typ `26 ns`, max `35 ns`.
  - *`CLK` (`cp_clk`) → `Q`:* `tPLH` typ `17 ns`, max `25 ns`; `tPHL` typ `22 ns`, max `30 ns`.
  - *Output Enable:* `tPZH` typ `15 ns`, max `23 ns`; `tPZL` typ `18 ns`, max `27 ns`.
  - *Output Disable:* `tPHZ` typ `11 ns`, max `20 ns`; `tPLZ` typ `11 ns`, max `17 ns`.
- **Phạm vi:** Reset bất đồng bộ (`mr`), nạp/giữ dữ liệu (`e1_n`, `e2_n`), điều khiển 3 trạng thái (`oe1_n`, `oe2_n`), `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Điều khiển xuất (3 trạng thái): `oe1_n = 1`, `oe2_n = 2`
  - Ngõ ra dữ liệu: `q1 = 3` (LSB), `q2 = 4`, `q3 = 5`, `q4 = 6` (MSB)
  - Xung nhịp & Reset: `cp_clk = 7`, `mr = 15`
  - Cho phép nạp (active-low): `e1_n = 9`, `e2_n = 10`
  - Dữ liệu vào: `d1 = 14` (LSB), `d2 = 13`, `d3 = 12`, `d4 = 11` (MSB)
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - *Ngõ ra (`oe1_n`, `oe2_n`):*
    - `oe1_n = 0, oe2_n = 0` → `Q = Q_int` (xuất dữ liệu).
    - `oe1_n = 1` hoặc `oe2_n = 1` → `Q = 4'bzzzz` (High-Z, không ảnh hưởng nội dung thanh ghi `Q_int`).
  - *Thanh ghi nội (`mr`, `cp_clk`, `e1_n`, `e2_n`):*
    - `mr = 1` → `Q_int = 4'b0000` (bất đồng bộ, không phụ thuộc `cp_clk`, `e1_n`, `e2_n`).
    - `mr = 0`, cạnh lên `cp_clk` (`0 → 1`):
      - `e1_n = 0, e2_n = 0` → `Q_int = D` (nạp dữ liệu).
      - `e1_n = 1` hoặc `e2_n = 1` → giữ nguyên `Q_int` (Hold).

## Test case

- **L173-010 (Reset bất đồng bộ `mr`):** Bật ngõ ra (`oe1_n = 0, oe2_n = 0`), nạp `D = 4'b1010`. Giữ `cp_clk` cố định (cả mức `0` và `1`), kéo `mr` lên `1`. Mong đợi: `{q4, q3, q2, q1}` lập tức về `4'b0000` (không chờ cạnh lên `cp_clk`).
- **L173-011 (Nạp dữ liệu đồng bộ khi `e1_n = 0, e2_n = 0`):** Đặt `mr = 0, oe1_n = 0, oe2_n = 0, e1_n = 0, e2_n = 0`. Lần lượt đưa `D = 4'b1010, 4'b0101, 4'b1111, 4'b0000`. Mong đợi: `Q` chỉ đổi bằng `D` tại cạnh lên `cp_clk`, không đổi khi `cp_clk` đang ổn định hoặc ở cạnh xuống.
- **L173-012 (Hold khi `e1_n` hoặc `e2_n` bằng `1`):** Đang giữ `Q = 4'b1010`, đặt `D = 4'b0101`. Lần lượt thử 3 tổ hợp `{e1_n, e2_n} = 2'b01, 2'b10, 2'b11` qua các cạnh lên `cp_clk`. Mong đợi: `Q` vẫn giữ nguyên `4'b1010`.
- **L173-020 (Điều khiển 3 trạng thái `oe1_n`, `oe2_n` và High-Z):** Nạp `Q_int = 4'b1010`. Lần lượt thử 3 tổ hợp `{oe1_n, oe2_n} = 2'b01, 2'b10, 2'b11`. Mong đợi: `Q === 4'bzzzz` (dùng phép so sánh tuyệt đối `===` / `!==`). Khi kéo cả hai về `0` trở lại, mong đợi `Q === 4'b1010` (dữ liệu bên trong không bị mất).
- **L173-021 (`x` và `z` ở đầu vào):**
  - Khi đang Reset (`mr = 1`) và bật ngõ ra (`oe1_n = 0, oe2_n = 0`), áp `x` hoặc `z` lên `d1..d4`, `e1_n`, `e2_n` → mong đợi `Q === 4'b0000`.
  - Khi đang nạp (`mr = 0, e1_n = 0, e2_n = 0`), áp `x` hoặc `z` vào `d1..d4` tại cạnh lên `cp_clk` → kiểm tra ngõ ra phản ánh `x`, sau đó thoát được về `4'b0000` khi kéo `mr = 1`.
- **L173-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện Reset, nạp `4'b1100`, tắt/bật `oe1_n`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `Q` đổi đúng giữa `4'b0000`, `4'b1100` và `4'bzzzz`.
- **L173-040 (`tPLH` / `tPHL` từ `CLR` → `Q` và `CLK` → `Q`):** Bật ngõ ra (`oe1_n = 0, oe2_n = 0`), kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
  - `CLR (mr) → Q`: `tPHL = 26 / 35 ns`.
  - `CLK (cp_clk) → Q`: `tPLH = 17 / 25 ns`, `tPHL = 22 / 30 ns`.
- **L173-041 (Output Enable & Output Disable):**
  - `tPZH` (từ `z → 1`): `15 / 23 ns`; `tPZL` (từ `z → 0`): `18 / 27 ns`.
  - `tPHZ` (từ `1 → z`): `11 / 20 ns`; `tPLZ` (từ `0 → z`): `11 / 17 ns`.
  - Kiểm tra tại trước/sau mốc `± 0.1 ns` bằng phép so sánh tuyệt đối `===` / `!==`.
- **L173-050 (Bắt lỗi đảo bit MSB/LSB khi ghép vào Thanh ghi A/B):** Nạp `D = 4'b0001` (`d1=1`), kiểm tra chỉ `q1=1`; sau đó nạp `D = 4'b1000` (`d4=1`), kiểm tra chỉ `q4=1` (lưu ý trên vỏ PDIP-16, thứ tự chân `d1..d4` từ 14→11 ngược chiều với `q1..q4` từ 3→6).

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map trong test plan khớp với chú thích pin RTL và mapping bit trong testbench.
- [ ] Pin map, điều kiện đo và 4 bộ giá trị timing đã đối chiếu với PDF của TI (`SDLS067A`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L173-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-021 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |
| L173-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_sn74ls173_typ.log`; `sim\logs\tb_sn74ls173_max.log` | 3cb10133e530b31224e83b103d6706c2a0ffcc4e |

## Ghi chú

- Trong máy tính 8-bit Ben Eater, chân `oe1_n` và `oe2_n` trên `74LS173` của Thanh ghi A/B thường nối cố định xuống `GND` để luôn xuất giá trị ra ALU, còn ngõ ra bus đi qua `74LS245`. Khi testbench mô phỏng cần giữ test đủ cả `oe1_n`/`oe2_n` để model dùng được cho mọi khối.
- Với các test case có trạng thái `z` (`L173-020`, `L173-041`), bắt buộc dùng toán tử so sánh tuyệt đối (`===` / `!==`).
- Pin map đã được đối chiếu PASS giữa plan, chú thích chân RTL và mapping bit/port trong testbench: `oe1_n=1`, `oe2_n=2`, `q1..q4=3..6`, `cp_clk=7`, `GND=8`, `e1_n=9`, `e2_n=10`, `d4..d1=11..14`, `mr=15`, `VCC=16`. Đây là kiểm tra tính nhất quán trong dự án; mục xác minh theo PDF TI vẫn để riêng.
- RTL tách delay cho `CP → Q`, `CLR → Q`, Output Enable và Output Disable; các tham số `T_PLH`/`T_PHL` chung cũ vẫn là giá trị mặc định tương thích. Timescale model là `1ns/1ps` để delay theo đơn vị ns được diễn giải đúng.
- Theo L173-021, `z` ở dữ liệu được nạp được chuẩn hóa thành `x`; reset bất đồng bộ vẫn ưu tiên và giữ `Q=0000` khi `D`, `e1_n` hoặc `e2_n` là `x`/`z`.
- ModelSim Intel FPGA Edition 2020.1: typical `58 checks`, maximum `60 checks`, cả hai `0 errors`; mọi test ID PASS. Log: `sim\logs\tb_sn74ls173_typ.log` và `sim\logs\tb_sn74ls173_max.log`.