# Test plan: `at28c64-15` (EEPROM 8K × 8, bus hai chiều 8 bit)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** đã chạy — ModelSim PASS (typical/max)

## Thông tin chung

- **Linh kiện:** AT28C64-15 / AT28C64X-15 (Atmel, PDIP-28 / SOIC-28).
- **Chức năng / hàm logic:** EEPROM 8K × 8 (13 đường địa chỉ `A0–A12`, bus dữ liệu hai chiều 8 bit `I/O0–I/O7`). Điều khiển đọc/ghi bằng `ce_n`, `oe_n`, `we_n`:
  - *Read:* `ce_n = 0`, `oe_n = 0`, `we_n = 1` → xuất dữ liệu tại địa chỉ hiện tại ra `q1..q8`.
  - *Hi-Z (Standby / Output Disable):* `ce_n = 1` hoặc `oe_n = 1` (khi không ghi) → ngõ ra `q1..q8` ở trạng thái trở kháng cao `8'bzzzz_zzzz`.
  - *Write:* xung thấp trên `we_n` hoặc `ce_n` khi `oe_n = 1` → ghi dữ liệu từ bus vào ô nhớ địa chỉ tương ứng.
- **Datasheet:** Atmel AT28C64/X – 0001G (pp. 2-193 to 2-203).
- **Timing** (speed grade **`-15`**; điều kiện đo `VCC = 5 V ± 10%`, input `0.0 V – 3.0 V` với `tr, tf < 20 ns`, mức đo `1.5 V`, tải `1.8 kΩ` lên `5 V` / `1.3 kΩ` xuống `GND`, `CL = 100 pF`; riêng `tDF` đo tại `CL = 5 pF`):
  - *`T_ACC` (Address → Output):* max `150 ns`.
  - *`T_CE` (`CE` → Output):* max `150 ns`.
  - *`T_OE` (`OE` → Output):* min `10 ns`, max `70 ns`.
  - *`T_DF` (`CE`/`OE` High → Hi-Z):* min `0 ns`, max `50 ns`.
  - *`T_OH` (Output Hold):* min `0 ns`.
- **Phạm vi:** Đọc/ghi theo điều kiện điều khiển của model, địa chỉ/dữ liệu biên, bus 3 trạng thái (`z`), `x`/`z` ở đầu vào và độ trễ mô phỏng (`-15`). **Không kiểm tra:** mức điện áp, dòng điện, nguồn, độ bền ghi/xóa.
- **Pin map:**
  - Địa chỉ (13 bit): `a1 = 10` (LSB), `a2 = 9`, `a3 = 8`, `a4 = 7`, `a5 = 6`, `a6 = 5`, `a7 = 4`, `a8 = 3`, `a9 = 25`, `a10 = 24`, `a11 = 21`, `a12 = 23`, `a13 = 2` (MSB).
  - Bus dữ liệu hai chiều (8 bit): `q1 = 11` (LSB), `q2 = 12`, `q3 = 13`, `q4 = 15`, `q5 = 16`, `q6 = 17`, `q7 = 18`, `q8 = 19` (MSB).
  - Điều khiển: `ce_n = 20`, `oe_n = 22`, `we_n = 27`.
  - Không nối / chức năng phụ: `nc = 1` (RDY/BUSY hoặc NC), `NC = 26`.
  - Nguồn: `GND = 14`, `VCC = 28` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `ce_n = 0, oe_n = 0, we_n = 1` → Read (`q = mem[addr]`).
  - `ce_n = 1` → Standby / Hi-Z (`q = 8'bzzzz_zzzz`).
  - `ce_n = 0, oe_n = 1, we_n = 1` → Output Disable / Hi-Z (`q = 8'bzzzz_zzzz`).
  - `ce_n = 0, oe_n = 1, we_n = 0` (hoặc xung thấp trên `ce_n` khi `oe_n = 1, we_n = 0`) → Write (`mem[addr] = q`).

## Test case

- **M28C64-010 (Ghi và đọc lại các địa chỉ biên):** Ghi dữ liệu vào địa chỉ đầu `13'h0000` (`8'hA5`), địa chỉ giữa `13'h1000` (`8'h5A`), và địa chỉ cuối `13'h1FFF` (`8'hFF`), sau đó đọc lại. Mong đợi: cả 3 ô nhớ trả về đúng dữ liệu đã ghi, không bị ghi đè chéo.
- **M28C64-011 (Quét mẫu dữ liệu & không mất dữ liệu giữa các lần đọc):** Ghi lần lượt các mẫu `8'h00, 8'hFF, 8'hAA, 8'h55, 8'h01, 8'h80` vào 6 địa chỉ liên tiếp (ví dụ `13'h0010`..`13'h0015`). Chuyển sang chế độ đọc và quét lại cả 6 địa chỉ. Mong đợi: dữ liệu khớp 100% (6 checks).
- **M28C64-012 (Chế độ ghi bằng xung `we_n` và xung `ce_n`):**
  - Thử ghi bằng cách giữ `ce_n = 0, oe_n = 1`, tạo xung thấp trên `we_n` → đọc lại xác nhận đúng dữ liệu.
  - Thử ghi bằng cách giữ `we_n = 0, oe_n = 1`, tạo xung thấp trên `ce_n` → đọc lại xác nhận đúng dữ liệu.
  - Xác nhận khi `oe_n = 0` và `we_n = 0`, chế độ ghi không ghi đè sai nếu model có khóa bảo vệ.
- **M28C64-020 (Chế độ Hi-Z và `x`/`z` ở đầu vào):**
  - Đặt `ce_n = 1` (Standby) và `ce_n = 0, oe_n = 1, we_n = 1` (Output Disable), thả nổi bus dữ liệu từ testbench. Mong đợi: `q === 8'bzzzz_zzzz` (dùng phép so sánh tuyệt đối `===`).
  - Áp `x` hoặc `z` vào một bit địa chỉ khi đang đọc (`ce_n = 0, oe_n = 0, we_n = 1`) → kiểm tra đầu ra phản ánh `x` hoặc giữ đúng hành vi model Verilog (dùng `!==`).
- **M28C64-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện 1 lần ghi `8'h3C` vào `13'h0123`, thả nổi bus, kéo `oe_n = 0, we_n = 1`, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `q === 8'h3C`.
- **M28C64-040 (`T_ACC` — Address → Output, `-15`):** Giữ `ce_n = 0, oe_n = 0, we_n = 1`. Đổi địa chỉ từ ô chứa `8'h00` sang ô chứa `8'hFF` tại `t0`. Kiểm tra dữ liệu đã ổn định đúng `8'hFF` sau `150 ns` (`t0 + 150 ns + 0.1 ns`). *(Nếu model dùng delay đúng max `150 ns`, kiểm tra thêm tại `t0 + 150 ns - 0.1 ns` chưa chuyển xong.)*
- **M28C64-041 (`T_CE`, `T_OE`, `T_DF`, `T_OH` — `-15`):**
  - `T_CE`: giữ `oe_n = 0, we_n = 1`, kéo `ce_n = 1 → 0`; kiểm tra đầu ra hợp lệ sau `150 ns` (`± 0.1 ns`).
  - `T_OE`: giữ `ce_n = 0, we_n = 1`, kéo `oe_n = 1 → 0`; kiểm tra đầu ra không đổi trước `10 ns` (`min`) và hợp lệ sau `70 ns` (`max`).
  - `T_DF`: kéo `ce_n` hoặc `oe_n` lên `1`; kiểm tra bus về `8'bzzzz_zzzz` sau `50 ns` (`max`) bằng `===`.
  - `T_OH`: khi đổi địa chỉ, kiểm tra hành vi giữ ngõ ra tối thiểu `0 ns`.
- **M28C64-050 (Kiểm tra độc lập từng đường địa chỉ / Bắt lỗi đảo chân `a1..a13`):** Ghi dữ liệu phân biệt vào các địa chỉ one-hot `13'h0001, 13'h0002, 13'h0004, ..., 13'h1000` (ví dụ giá trị lần lượt là `8'h01..8'h0D`). Đọc lại từng địa chỉ một. Nếu bất kỳ đường địa chỉ nào bị đấu chéo hoặc ngược thứ tự chân, dữ liệu đọc lại sẽ lệch ngay lập tức.

## Tiêu chí đóng

- [x] Biên dịch sạch, không cảnh báo.
- [x] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [x] Pin map đã đối chiếu giữa test plan, chú thích pin RTL và mapping port/bus trong testbench.
- [ ] Pin map (PDIP-28), điều kiện đo và bộ timing (`-15`) đã đối chiếu với PDF của Atmel (`0001G`).
- [x] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| M28C64-010 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-011 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-012 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-020 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-030 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-040 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-041 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |
| M28C64-050 | PASS (ModelSim) | 28/12/2026 | `sim\logs\tb_at28c64_15_typ.log`; `sim\logs\tb_at28c64_15_max.log` | 5724675cce5c49446c434c41bb4806464c974bfd |

## Ghi chú

- Do bus `q1..q8` là kiểu `inout`, trong testbench luôn thả nổi driver ngoài về `8'bzzzz_zzzz` **trước** khi bật `oe_n = 0` để tránh tranh chấp bus giả.
- Trên vỏ PDIP-28 của `AT28C64`, thứ tự các đường địa chỉ cao (`a9..a13`) không nằm liền kề nhau — cần đối chiếu kỹ `M28C64-050` khi đưa vào mạch giải mã lệnh/microcode của máy tính 8-bit.
- Pin map đã được đối chiếu PASS giữa plan, chú thích chân RTL và mapping port/bus trong testbench: `nc=1`, `a13=2`, `a8=3`, `a7=4`, `a6=5`, `a5=6`, `a4=7`, `a3=8`, `a2=9`, `a1=10`, `q1..q3=11..13`, `GND=14`, `q4..q8=15..19`, `ce_n=20`, `a11=21`, `oe_n=22`, `a12=23`, `a10=24`, `a9=25`, `NC=26`, `we_n=27`, `VCC=28`. Việc xác minh độc lập theo PDF Atmel vẫn chưa thực hiện.
- ModelSim Intel FPGA Edition 2020.1: typical và maximum đều `45 checks`, `0 errors`; mọi test ID PASS. Vì bảng timing của plan chỉ nêu giới hạn max (ngoại trừ min/max cho `T_OE`/`T_DF`), cả hai lần chạy timing DUT đều dùng các giới hạn max `T_ACC=150 ns`, `T_CE=150 ns`, `T_OE=70 ns`, `T_DF=50 ns`, `T_OH=0 ns`. Log: `sim\logs\tb_at28c64_15_typ.log` và `sim\logs\tb_at28c64_15_max.log`.
- `T_OH` min `0 ns` được kiểm tra bằng việc dữ liệu cũ còn quan sát được tại `1 ps` sau đổi địa chỉ; RTL hiện không dùng tham số `T_OH` trong một đường delay riêng.