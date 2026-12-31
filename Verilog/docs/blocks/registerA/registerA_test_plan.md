# Test plan: `registerA` (Thanh ghi A 8 bit của máy tính 8-bit)

**Phiên bản:** 1.0 · **Ngày:** 29/12/2026 · **Trạng thái:** draft — đã chạy 31/12/2026

## Mục tiêu

- Xác minh block `registerA.v` triển khai đúng Thanh ghi A 8 bit theo schematic A-register.
- Test toàn bộ không gian dữ liệu 8 bit: 256 giá trị `8'h00` → `8'hFF`.
- Xác minh dữ liệu được nạp, lưu giữ, reset bất đồng bộ, và xuất ra bus.
- Test các trường hợp đối lập: `00 ↔ FF`, `AA ↔ 55`, `AI=0 ↔ AI=1`, `AO=0 ↔ AO=1`, `CLR=0 ↔ CLR=1`.
- Không thay thế test plan của `sn74ls173`/`sn74ls245`; test plan này kiểm tra tích hợp hai IC 74LS173 và một IC 74LS245 trong block `registerA`.

## Phạm vi

- **RTL:** `Verilog/rtl/registerA.v`.
- **IC bên trong:** hai `sn74ls173`, một `sn74ls245`.
- **Port block:**
  - `bus1..bus8`: bus 8 bit hai chiều, LSB → MSB.
  - `clk`: xung nhịp.
  - `clr`: reset bất đồng bộ active-high.
  - `ao_n`: active-low, điều khiển 74LS245 đưa A register lên bus.
  - `ai_n`: active-low, cho phép nạp dữ liệu từ bus vào register.
  - `a1..a8`: đầu ra trực tiếp của A register, LSB → MSB.
- **Không kiểm tra:** mức điện áp, dòng điện, nguồn, control ROM, timing của toàn bộ máy tính.
- **Không coi là pass:** testbench chỉ kiểm tra một vài mẫu đại diện thay vì toàn bộ 256 giá trị.

## Wiring cần xác minh

- `u_4bit_regA_low`:
  - `D1..D4 = bus1..bus4`.
  - `Q1..Q4 = a1..a4`.
  - `E1_n/E2_n = ai_n`.
  - `CP = clk`.
  - `MR = clr`.
  - `OE1_n/OE2_n = 0` cố định.
- `u_4bit_regA_high`:
  - `D1..D4 = bus5..bus8`.
  - `Q1..Q4 = a5..a8`.
  - `E1_n/E2_n = ai_n`.
  - `CP = clk`.
  - `MR = clr`.
  - `OE1_n/OE2_n = 0` cố định.
- `u_dir`:
  - `A1..A8 = a1..a8`.
  - `B1..B8 = bus1..bus8`.
  - `dir = 1` cố định, nên truyền `A → B`.
  - `ce_n = ao_n`.
  - `ao_n = 0` → 74LS245 bật, bus nhận giá trị A register.
  - `ao_n = 1` → 74LS245 cách ly, bus được testbench hoặc phần khác của máy tính lái.

## Bảng chức năng tóm tắt

| `clr` | cạnh lên `clk` | `ai_n` | `ao_n` | Hành vi mong đợi |
|---|---|---|---|---|
| 1 | bất kỳ | bất kỳ | bất kỳ | `A_register = 00`; reset bất đồng bộ, không chờ cạnh lên clk |
| 0 | 0 → 1 | 0 | bất kỳ | `A_register = BUS` |
| 0 | 0 → 1 | 1 | bất kỳ | `A_register` giữ nguyên |
| 0 | không có cạnh lên | bất kỳ | bất kỳ | `A_register` không đổi |
| 0 | bất kỳ | bất kỳ | 0 | bus được 74LS245 đưa giá trị `A_register` lên |
| 0 | bất kỳ | bất kỳ | 1 | 74LS245 cách ly; bus do bên ngoài lái |

Lưu ý:

- `clr = 1` luôn ưu tiên reset, kể cả khi có cạnh lên `clk`.
- `ai_n = 0` và `ao_n = 0` đồng thời tạo một vòng tự tải: 74LS245 đưa A lên bus, hai 74LS173 nạp bus vào chính register. Test plan block không xem đây là control combination hợp lệ nếu control ROM thực tế không phát sinh.
- `ao_n = 0` và bên ngoài lái bus khác với giá trị A tạo tranh chấp bus; đây là tình huống bị cấm.

## Trạng thái khởi động

`registerA.v` không có reset khởi động nội bộ. Hai `sn74ls173` dùng `reg [3:0] q_int`/`q_out` chưa được gán giá trị khởi động; trước khi `clr = 1`, trạng thái nội bộ của register không được bảo đảm.

Vì vậy:

- Không được kỳ vọng `A_register = 00` ngay sau power-up nếu chưa kéo `clr`.
- Trạng thái khởi động hợp lệ để test là `A_register` chưa xác định.
- Testbench phải assert `clr = 1` trước khi test chức năng.
- Sau `clr = 1`, testbench phải kiểm tra `A_register = 00` và bus = 00 khi `ao_n = 0`.
- Nếu testbench không reset trước, mọi kết quả về dữ liệu khởi động là không xác định và không được coi là pass/fail của block.

## Tình huống bị cấm

Các trường hợp sau không được dùng làm stimulus hợp lệ:

- `ao_n = 0` trong khi bên ngoài lái bus khác với giá trị A register.
- `ao_n = 0` trong khi bus bị lái đồng thời bởi phần khác của máy tính.
- `clk`, `clr`, `ai_n`, `ao_n` ở trạng thái `x` hoặc `z` trong test chức năng hợp lệ.
- `clk` có cạnh lên trong khi `clk` đang `x` hoặc `z`.
- `clr` ở `x` hoặc `z` trong khi đang kiểm tra reset priority.
- Bus có `x`/`z` ở từng bit trong khi đang kiểm tra load 8-bit hợp lệ.
- `ao_n = 0` và `ai_n = 0` đồng thời nếu control ROM thực tế không phát sinh; test plan block không xác minh control ROM.
- Bên ngoài lái bus trong khi `ao_n = 0` và 74LS245 đang bật.

Các trường hợp `x`/`z` ở dữ liệu bus chỉ được dùng trong test riêng để kiểm tra hành vi model Verilog; không được dùng để chứng minh dữ liệu hợp lệ.

## Test case

### RA-010 — Reset bất đồng bộ và trạng thái khởi động

- Assert `clr = 1` khi `clk = 0`, `ai_n = 1`, `ao_n = 1`.
- Kiểm tra `a1..a8 = 00` sau reset.
- Set `ao_n = 0`, thả bus, kiểm tra `bus1..bus8 = 00`.
- Assert `clr = 1` khi `clk = 1`, giữ `clk` cố định.
- Kiểm tra `a1..a8 = 00` không chờ cạnh lên `clk`.
- Load `8'hFF` trước, sau đó assert `clr = 1` khi `clk = 0` và khi `clk = 1`.
- Mỗi lần reset phải đưa `A_register = 00`.
- Mong đợi: reset bất đồng bộ đúng ở cả hai mức clk.

### RA-020 — Exhaustive load toàn bộ 256 giá trị

- Sau reset, set `ao_n = 1`, `ai_n = 0`, `clk = 0`.
- Với `value = 0..255`:
  - Testbench lái bus bằng `value`.
  - Tạo cạnh lên `clk`.
  - Kiểm tra `a1..a8 === value`.
  - Set `ao_n = 0`, thả bus.
  - Kiểm tra `bus1..bus8 === value`.
  - Set `ao_n = 1`, testbench lại lái bus cho vector kế tiếp.
- Mỗi vector phải kiểm tra cả:
  - đầu ra trực tiếp `A_register`.
  - bus output khi `ao_n = 0`.
- Mọi vector `00` → `FF` phải được kiểm tra.
- Mong đợi: 256/256 giá trị nạp đúng và xuất đúng.

### RA-021 — Exhaustive hold toàn bộ 256 giá trị

- Với `value = 0..255`:
  - Load `value` bằng RA-020 hoặc một setup load riêng.
  - Set `ai_n = 1`.
  - Set `ao_n = 1`, testbench lái bus bằng `~value`.
  - Tạo một cạnh lên `clk`.
  - Kiểm tra `a1..a8 === value`.
  - Set `ao_n = 0`, thả bus.
  - Kiểm tra `bus1..bus8 === value`.
  - Tạo thêm một cạnh lên `clk` nữa với bus vẫn là `~value`.
  - Kiểm tra `A_register` vẫn là `value`.
- Mỗi vector `00` → `FF` phải được kiểm tra.
- Mong đợi: 256/256 giá trị được giữ nguyên khi `ai_n = 1`, kể cả khi bus đổi sang bit-complement.

### RA-030 — Cặp giá trị đối lập

- Test các cặp:
  - `00 ↔ FF`
  - `AA ↔ 55`
  - `01 ↔ FE`
  - `80 ↔ 7F`
- Với mỗi cặp:
  - Load giá trị đầu.
  - Kiểm tra `A_register` và bus.
  - Load giá trị đối lập.
  - Kiểm tra mọi bit đảo đúng.
  - Set `ai_n = 1`, đưa bus về giá trị đầu, tạo cạnh lên clk.
  - Kiểm tra register vẫn giữ giá trị đối lập.
- Mong đợi: mọi bit đổi theo đúng cực đối lập và hold không bị ảnh hưởng bởi bus.

### RA-040 — Reset priority với clock và load

- Load `8'hA5`.
- Set `ai_n = 0`, bus = `8'h5A`.
- Assert `clr = 1` trước hoặc cùng lúc với cạnh lên `clk`.
- Kiểm tra `A_register = 00`, không nạp `5A`.
- Deassert `clr = 0`.
- Tạo cạnh lên `clk` tiếp theo với `ai_n = 0`, bus = `5A`.
- Kiểm tra `A_register = 5A`.
- Mong đợi: reset ưu tiên load; sau reset deassert, load bình thường hoạt động.

### RA-050 — Output control `ao_n`

- Load `8'hA5`.
- Set `ao_n = 1`, thả/để bus do testbench lái.
- Testbench lái bus = `8'h3C`.
- Kiểm tra `A_register = A5`, bus = 3C.
- Set `ao_n = 0`, testbench thả bus.
- Kiểm tra bus = A5.
- Set `ao_n = 1`, testbench lái bus = 00.
- Kiểm tra bus = 00.
- Repeat với `A_register = 00`, `FF`, `55`.
- Mong đợi:
  - `ao_n = 1` → 74LS245 cách ly, bus do bên ngoài lái.
  - `ao_n = 0` → bus nhận A register.

### RA-060 — Input control `ai_n`

- Load `8'h5A` với `ai_n = 0`.
- Set `ai_n = 1`, bus = `8'hA5`, tạo cạnh lên clk.
- Kiểm tra `A_register = 5A`.
- Set `ai_n = 0`, bus = `A5`, tạo cạnh lên clk.
- Kiểm tra `A_register = A5`.
- Repeat với `ai_n = 1` và bus `00`, `FF`, `55`.
- Mong đợi: `ai_n = 0` nạp, `ai_n = 1` giữ.

### RA-070 — Cạnh clk và mức ổn định

- Load `8'h33`.
- Khi `clk = 0`, đổi bus thành `8'hCC`, kiểm tra `A_register` vẫn `33`.
- Khi `clk = 1`, đổi bus thành `8'hCC`, kiểm tra `A_register` vẫn `33`.
- Tạo cạnh xuống `clk`, kiểm tra `A_register` vẫn `33`.
- Tạo cạnh lên `clk` với `ai_n = 0`, kiểm tra `A_register = CC`.
- Mong đợi: chỉ cạnh lên clk mới nạp dữ liệu; cạnh xuống và mức ổn định không nạp.

### RA-080 — Trường hợp đối lập của control

- Test từng cặp đối lập:
  - `ai_n = 0 ↔ ai_n = 1`.
  - `ao_n = 0 ↔ ao_n = 1`.
  - `clr = 0 ↔ clr = 1`.
  - `clk = 1 → 0` falling edge; kiểm tra mức `clk = 0` và `clk = 1` ổn định.
- Với mỗi cặp:
  - Đặt trạng thái trước.
  - Thực hiện tác động đối lập.
  - Kiểm tra dữ liệu trực tiếp `A_register` và bus output.
- Mong đợi:
  - `ai_n` đổi load/hold.
  - `ao_n` đổi bus external/output.
  - `clr` đổi reset/normal.
  - `clk` falling hoặc mức ổn định không tự nạp; không test `0 → 1` vì đó luôn là rising edge.

### RA-090 — `x`/`z` ở dữ liệu và control

- Với bus dữ liệu `x` hoặc `z` tại cạnh lên clk và `ai_n = 0`:
  - Kiểm tra hành vi theo model `sn74ls173`: `z` dữ liệu được chuẩn hóa thành `x`.
  - Sau đó assert `clr = 1`, kiểm tra reset về 00.
- Với `ai_n = x/z`, `ao_n = x/z`, `clr = x/z`, `clk = x/z`:
  - Không được coi là test chức năng hợp lệ.
  - Chỉ được dùng để xác nhận model không phải behavior được bảo đảm.
- Mong đợi:
  - Không dùng kết quả `x/z` control để chứng minh block hoạt động hợp lệ.
  - Dữ liệu `z` nạp được chuẩn hóa thành `x` theo model hiện tại.

### RA-100 — Timing zero-delay / typical / maximum

- **Zero-delay:** instance không override timing; assert reset, load `55`, output bus, kiểm tra sau `1 ps` (`#0.001`).
- **Typical:** dùng profile timing_typ.
- **Maximum:** dùng profile timing_max.
- Kiểm tra:
  - `CLR → A`: `tPHL = 26/35 ns`.
  - `CLK → A`: `tPLH = 17/25 ns`, `tPHL = 22/30 ns`.
  - `AO/CE → BUS enable`: `tPZL = 27/40 ns`, `tPZH = 25/40 ns`.
  - `AO/CE → BUS disable`: `tPLZ = 15/25 ns`, `tPHZ = 15/28 ns`.
- Kiểm tra trước/sau mốc `±0.1 ns`.
- Mong đợi:
  - Zero-delay thay đổi sau `1 ps`.
  - Typical/max thay đổi đúng tại timing path tương ứng.

## Tiêu chí đóng

- [x] Testbench compile sạch, không warning.
- [x] Testbench chạy zero-delay, typical và maximum.
- [x] RA-010 reset async và reset priority PASS.
- [x] RA-020 256/256 giá trị load + bus output PASS.
- [x] RA-021 256/256 giá trị hold PASS.
- [x] RA-030 cặp đối lập PASS.
- [x] RA-040 reset priority PASS.
- [x] RA-050 `ao_n` output control PASS.
- [x] RA-060 `ai_n` input control PASS.
- [x] RA-070 clock edge PASS.
- [x] RA-080 control đối lập PASS.
- [x] RA-090 hành vi `x/z` được phân loại đúng.
- [x] RA-100 timing zero/typ/max PASS.
- [x] Kết quả log được lưu và final line là `PASS`.
- [x] Pin map/wiring block đã đối chiếu với `registerA.v` và schematic A-register.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Commit |
|---|---|---|---|---|
| RA-010 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-020 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-021 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-030 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-040 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-050 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-060 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-070 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-080 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-090 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |
| RA-100 | PASS zero/typ/max | 31/12/2026 | `sim/logs/registerA_zero.log`, `sim/logs/registerA_typ.log`, `sim/logs/registerA_max.log` | `9ec0995` |

## Ghi chú

- `registerA.v` không có initial reset; testbench phải reset trước mọi test chức năng.
- `bus1..bus8` là `inout`; testbench phải chuyển đúng giữa drive và release:
  - `ao_n = 1` → 74LS245 cách ly, testbench được phép drive bus.
  - `ao_n = 0` → 74LS245 bật, testbench phải thả bus.
- `ao_n = 0` và bên ngoài drive bus khác với A tạo tranh chấp bus; không được dùng làm stimulus hợp lệ.
- Test exhaustive 256 giá trị phải dùng vòng lặp `0..255`, không dùng một vài mẫu đại diện.
- Test hold phải đổi bus sang bit-complement để chứng minh register không nạp lại dữ liệu.
- Test opposing pairs phải kiểm tra từng bit, không chỉ kiểm tra whole-byte equality.

### Chạy từ thư mục ..\Verilog
**Zero-delay**
``` vlog libmodules/sn74ls173.v libmodules/sn74ls245_ch.v libmodules/sn74ls245.v rtl/registerA.v tb/tb_registerA.v
vsim -c work.tb_registerA -do "run -all; quit -f" ```
**Typical timing**
``` vlog +define+TIMING_TYP libmodules/sn74ls173.v libmodules/sn74ls245_ch.v libmodules/sn74ls245.v rtl/registerA.v tb/tb_registerA.v
vsim -c work.tb_registerA -do "run -all; quit -f" ```
**Maximum timing**
``` vlog +define+TIMING_MAX libmodules/sn74ls173.v libmodules/sn74ls245_ch.v libmodules/sn74ls245.v rtl/registerA.v tb/tb_registerA.v
vsim -c work.tb_registerA -do "run -all; quit -f" ```