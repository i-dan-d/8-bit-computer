# Test plan: `registerB` (Thanh ghi B 8 bit của máy tính 8-bit)

**Phiên bản:** 1.0 · **Ngày:** 29/12/2026 · **Trạng thái:** draft — chưa chạy

## Mục tiêu

- Xác minh block `registerB.v` triển khai đúng Thanh ghi B 8 bit theo schematic B-register.
- Test toàn bộ không gian dữ liệu 8 bit: 256 giá trị `8'h00` → `8'hFF`.
- Xác minh dữ liệu được nạp, lưu giữ, reset bất đồng bộ, và xuất ra bus.
- Test các trường hợp đối lập: `00 ↔ FF`, `AA ↔ 55`, `BI=0 ↔ BI=1`, `BO=0 ↔ BO=1`, `CLR=0 ↔ CLR=1`.
- Không thay thế test plan của `sn74ls173`/`sn74ls245`; test plan này kiểm tra tích hợp hai IC 74LS173 và một IC 74LS245 trong block `registerB`.

## Phạm vi

- **RTL:** `Verilog/rtl/registerB.v`.
- **IC bên trong:** hai `sn74ls173`, một `sn74ls245`.
- **Port block:**
  - `bus1..bus8`: bus 8 bit hai chiều, LSB → MSB.
  - `clk`: xung nhịp.
  - `clr`: reset bất đồng bộ active-high.
  - `bo_n`: active-low, điều khiển 74LS245 đưa B register lên bus.
  - `bi_n`: active-low, cho phép nạp dữ liệu từ bus vào register.
  - `b1..b8`: đầu ra trực tiếp của B register, LSB → MSB.
- **Không kiểm tra:** mức điện áp, dòng điện, nguồn, control ROM, timing của toàn bộ máy tính.
- **Không coi là pass:** testbench chỉ kiểm tra một vài mẫu đại diện thay vì toàn bộ 256 giá trị.

## Wiring cần xác minh

- `u_4bit_reg_low`:
  - `D1..D4 = bus1..bus4`.
  - `Q1..Q4 = b1..b4`.
  - `E1_n/E2_n = bi_n`.
  - `CP = clk`.
  - `MR = clr`.
  - `OE1_n/OE2_n = 0` cố định.
- `u_4bit_reg_high`:
  - `D1..D4 = bus5..bus8`.
  - `Q1..Q4 = b5..b8`.
  - `E1_n/E2_n = bi_n`.
  - `CP = clk`.
  - `MR = clr`.
  - `OE1_n/OE2_n = 0` cố định.
- `u_dir`:
  - `A1..A8 = b1..b8`.
  - `B1..B8 = bus1..bus8`.
  - `dir = 1` cố định, nên truyền `A → B`.
  - `ce_n = bo_n`.
  - `bo_n = 0` → 74LS245 bật, bus nhận giá trị B register.
  - `bo_n = 1` → 74LS245 cách ly, bus được testbench hoặc phần khác của máy tính lái.

## Bảng chức năng tóm tắt

| `clr` | cạnh lên `clk` | `bi_n` | `bo_n` | Hành vi mong đợi |
|---|---|---|---|---|
| 1 | bất kỳ | bất kỳ | bất kỳ | `B_register = 00`; reset bất đồng bộ, không chờ cạnh lên clk |
| 0 | 0 → 1 | 0 | bất kỳ | `B_register = BUS` |
| 0 | 0 → 1 | 1 | bất kỳ | `B_register` giữ nguyên |
| 0 | không có cạnh lên | bất kỳ | bất kỳ | `B_register` không đổi |
| 0 | bất kỳ | bất kỳ | 0 | bus được 74LS245 đưa giá trị `B_register` lên |
| 0 | bất kỳ | bất kỳ | 1 | 74LS245 cách ly; bus do bên ngoài lái |

Lưu ý:

- `clr = 1` luôn ưu tiên reset, kể cả khi có cạnh lên `clk`.
- `bi_n = 0` và `bo_n = 0` đồng thời tạo một vòng tự tải: 74LS245 đưa B lên bus, hai 74LS173 nạp bus vào chính register. Test plan block không xem đây là control combination hợp lệ nếu control ROM thực tế không phát sinh.
- `bo_n = 0` và bên ngoài lái bus khác với giá trị B tạo tranh chấp bus; đây là tình huống bị cấm.

## Trạng thái khởi động

`registerB.v` không có reset khởi động nội bộ. Hai `sn74ls173` dùng `reg [3:0] q_int`/`q_out` chưa được gán giá trị khởi động; trước khi `clr = 1`, trạng thái nội bộ của register không được bảo đảm.

Vì vậy:

- Không được kỳ vọng `B_register = 00` ngay sau power-up nếu chưa kéo `clr`.
- Trạng thái khởi động hợp lệ để test là `B_register` chưa xác định.
- Testbench phải assert `clr = 1` trước khi test chức năng.
- Sau `clr = 1`, testbench phải kiểm tra `B_register = 00` và bus = 00 khi `bo_n = 0`.
- Nếu testbench không reset trước, mọi kết quả về dữ liệu khởi động là không xác định và không được coi là pass/fail của block.

## Tình huống bị cấm

Các trường hợp sau không được dùng làm stimulus hợp lệ:

- `bo_n = 0` trong khi bên ngoài lái bus khác với giá trị B register.
- `bo_n = 0` trong khi bus bị lái đồng thời bởi phần khác của máy tính.
- `clk`, `clr`, `bi_n`, `bo_n` ở trạng thái `x` hoặc `z` trong test chức năng hợp lệ.
- `clk` có cạnh lên trong khi `clk` đang `x` hoặc `z`.
- `clr` ở `x` hoặc `z` trong khi đang kiểm tra reset priority.
- Bus có `x`/`z` ở từng bit trong khi đang kiểm tra load 8-bit hợp lệ.
- `bo_n = 0` và `bi_n = 0` đồng thời nếu control ROM thực tế không phát sinh; test plan block không xác minh control ROM.
- Bên ngoài lái bus trong khi `bo_n = 0` và 74LS245 đang bật.

Các trường hợp `x`/`z` ở dữ liệu bus chỉ được dùng trong test riêng để kiểm tra hành vi model Verilog; không được dùng để chứng minh dữ liệu hợp lệ.

## Test case

### RB-010 — Reset bất đồng bộ và trạng thái khởi động

- Assert `clr = 1` khi `clk = 0`, `bi_n = 1`, `bo_n = 1`.
- Kiểm tra `b1..b8 = 00` sau reset.
- Set `bo_n = 0`, thả bus, kiểm tra `bus1..bus8 = 00`.
- Assert `clr = 1` khi `clk = 1`, giữ `clk` cố định.
- Kiểm tra `b1..b8 = 00` không chờ cạnh lên `clk`.
- Load `8'hFF` trước, sau đó assert `clr = 1` khi `clk = 0` và khi `clk = 1`.
- Mỗi lần reset phải đưa `B_register = 00`.
- Mong đợi: reset bất đồng bộ đúng ở cả hai mức clk.

### RB-020 — Exhaustive load toàn bộ 256 giá trị

- Sau reset, set `bo_n = 1`, `bi_n = 0`, `clk = 0`.
- Với `value = 0..255`:
  - Testbench lái bus bằng `value`.
  - Tạo cạnh lên `clk`.
  - Kiểm tra `b1..b8 === value`.
  - Set `bo_n = 0`, thả bus.
  - Kiểm tra `bus1..bus8 === value`.
  - Set `bo_n = 1`, testbench lại lái bus cho vector kế tiếp.
- Mỗi vector phải kiểm tra cả:
  - đầu ra trực tiếp `B_register`.
  - bus output khi `bo_n = 0`.
- Mọi vector `00` → `FF` phải được kiểm tra.
- Mong đợi: 256/256 giá trị nạp đúng và xuất đúng.

### RB-021 — Exhaustive hold toàn bộ 256 giá trị

- Với `value = 0..255`:
  - Load `value` bằng RB-020 hoặc một setup load riêng.
  - Set `bi_n = 1`.
  - Set `bo_n = 1`, testbench lái bus bằng `~value`.
  - Tạo một cạnh lên `clk`.
  - Kiểm tra `b1..b8 === value`.
  - Set `bo_n = 0`, thả bus.
  - Kiểm tra `bus1..bus8 === value`.
  - Tạo thêm một cạnh lên `clk` nữa với bus vẫn là `~value`.
  - Kiểm tra `B_register` vẫn là `value`.
- Mỗi vector `00` → `FF` phải được kiểm tra.
- Mong đợi: 256/256 giá trị được giữ nguyên khi `bi_n = 1`, kể cả khi bus đổi sang bit-complement.

### RB-030 — Cặp giá trị đối lập

- Test các cặp:
  - `00 ↔ FF`
  - `AA ↔ 55`
  - `01 ↔ FE`
  - `80 ↔ 7F`
- Với mỗi cặp:
  - Load giá trị đầu.
  - Kiểm tra `B_register` và bus.
  - Load giá trị đối lập.
  - Kiểm tra mọi bit đảo đúng.
  - Set `bi_n = 1`, đưa bus về giá trị đầu, tạo cạnh lên clk.
  - Kiểm tra register vẫn giữ giá trị đối lập.
- Mong đợi: mọi bit đổi theo đúng cực đối lập và hold không bị ảnh hưởng bởi bus.

### RB-040 — Reset priority với clock và load

- Load `8'hA5`.
- Set `bi_n = 0`, bus = `8'h5A`.
- Assert `clr = 1` trước hoặc cùng lúc với cạnh lên `clk`.
- Kiểm tra `B_register = 00`, không nạp `5A`.
- Deassert `clr = 0`.
- Tạo cạnh lên `clk` tiếp theo với `bi_n = 0`, bus = `5A`.
- Kiểm tra `B_register = 5A`.
- Mong đợi: reset ưu tiên load; sau reset deassert, load bình thường hoạt động.

### RB-050 — Output control `bo_n`

- Load `8'hA5`.
- Set `bo_n = 1`, thả/để bus do testbench lái.
- Testbench lái bus = `8'h3C`.
- Kiểm tra `B_register = A5`, bus = 3C.
- Set `bo_n = 0`, testbench thả bus.
- Kiểm tra bus = A5.
- Set `bo_n = 1`, testbench lái bus = 00.
- Kiểm tra bus = 00.
- Repeat với `B_register = 00`, `FF`, `55`.
- Mong đợi:
  - `bo_n = 1` → 74LS245 cách ly, bus do bên ngoài lái.
  - `bo_n = 0` → bus nhận B register.

### RB-060 — Input control `bi_n`

- Load `8'h5A` với `bi_n = 0`.
- Set `bi_n = 1`, bus = `8'hA5`, tạo cạnh lên clk.
- Kiểm tra `B_register = 5A`.
- Set `bi_n = 0`, bus = `A5`, tạo cạnh lên clk.
- Kiểm tra `B_register = A5`.
- Repeat với `bi_n = 1` và bus `00`, `FF`, `55`.
- Mong đợi: `bi_n = 0` nạp, `bi_n = 1` giữ.

### RB-070 — Cạnh clk và mức ổn định

- Load `8'h33`.
- Khi `clk = 0`, đổi bus thành `8'hCC`, kiểm tra `B_register` vẫn `33`.
- Khi `clk = 1`, đổi bus thành `8'hCC`, kiểm tra `B_register` vẫn `33`.
- Tạo cạnh xuống `clk`, kiểm tra `B_register` vẫn `33`.
- Tạo cạnh lên `clk` với `bi_n = 0`, kiểm tra `B_register = CC`.
- Mong đợi: chỉ cạnh lên clk mới nạp dữ liệu; cạnh xuống và mức ổn định không nạp.

### RB-080 — Trường hợp đối lập của control

- Test từng cặp đối lập:
  - `bi_n = 0 ↔ bi_n = 1`.
  - `bo_n = 0 ↔ bo_n = 1`.
  - `clr = 0 ↔ clr = 1`.
  - `clk = 0 ↔ clk = 1` khi không có cạnh lên.
- Với mỗi cặp:
  - Đặt trạng thái trước.
  - Thực hiện tác động đối lập.
  - Kiểm tra dữ liệu trực tiếp `B_register` và bus output.
- Mong đợi:
  - `bi_n` đổi load/hold.
  - `bo_n` đổi bus external/output.
  - `clr` đổi reset/normal.
  - `clk` đổi mức nhưng không tự nạp nếu không có cạnh lên.

### RB-090 — `x`/`z` ở dữ liệu và control

- Với bus dữ liệu `x` hoặc `z` tại cạnh lên clk và `bi_n = 0`:
  - Kiểm tra hành vi theo model `sn74ls173`: `z` dữ liệu được chuẩn hóa thành `x`.
  - Sau đó assert `clr = 1`, kiểm tra reset về 00.
- Với `bi_n = x/z`, `bo_n = x/z`, `clr = x/z`, `clk = x/z`:
  - Không được coi là test chức năng hợp lệ.
  - Chỉ được dùng để xác nhận model không phải behavior được bảo đảm.
- Mong đợi:
  - Không dùng kết quả `x/z` control để chứng minh block hoạt động hợp lệ.
  - Dữ liệu `z` nạp được chuẩn hóa thành `x` theo model hiện tại.

### RB-100 — Timing zero-delay / typical / maximum

- **Zero-delay:** instance không override timing; assert reset, load `55`, output bus, kiểm tra sau `1 ps` (`#0.001`).
- **Typical:** dùng profile timing_typ.
- **Maximum:** dùng profile timing_max.
- Kiểm tra:
  - `CLR → B`: `tPHL = 26/35 ns`.
  - `CLK → B`: `tPLH = 17/25 ns`, `tPHL = 22/30 ns`.
  - `BO/CE → BUS enable`: `tPZL = 27/40 ns`, `tPZH = 25/40 ns`.
  - `BO/CE → BUS disable`: `tPLZ = 15/25 ns`, `tPHZ = 15/28 ns`.
- Kiểm tra trước/sau mốc `±0.1 ns`.
- Mong đợi:
  - Zero-delay thay đổi sau `1 ps`.
  - Typical/max thay đổi đúng tại timing path tương ứng.

## Tiêu chí đóng

- [ ] Testbench compile sạch, không warning.
- [ ] Testbench chạy zero-delay, typical và maximum.
- [ ] RB-010 reset async và reset priority PASS.
- [ ] RB-020 256/256 giá trị load + bus output PASS.
- [ ] RB-021 256/256 giá trị hold PASS.
- [ ] RB-030 cặp đối lập PASS.
- [ ] RB-040 reset priority PASS.
- [ ] RB-050 `bo_n` output control PASS.
- [ ] RB-060 `bi_n` input control PASS.
- [ ] RB-070 clock edge PASS.
- [ ] RB-080 control đối lập PASS.
- [ ] RB-090 hành vi `x/z` được phân loại đúng.
- [ ] RB-100 timing zero/typ/max PASS.
- [ ] Kết quả log được lưu và final line là `PASS`.
- [ ] Pin map/wiring block đã đối chiếu với `registerB.v` và schematic B-register.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Commit |
|---|---|---|---|---|
| RB-010 | CHƯA CHẠY | — | — | — |
| RB-020 | CHƯA CHẠY | — | — | — |
| RB-021 | CHƯA CHẠY | — | — | — |
| RB-030 | CHƯA CHẠY | — | — | — |
| RB-040 | CHƯA CHẠY | — | — | — |
| RB-050 | CHƯA CHẠY | — | — | — |
| RB-060 | CHƯA CHẠY | — | — | — |
| RB-070 | CHƯA CHẠY | — | — | — |
| RB-080 | CHƯA CHẠY | — | — | — |
| RB-090 | CHƯA CHẠY | — | — | — |
| RB-100 | CHƯA CHẠY | — | — | — |

## Ghi chú

- `registerB.v` không có initial reset; testbench phải reset trước mọi test chức năng.
- `bus1..bus8` là `inout`; testbench phải chuyển đúng giữa drive và release:
  - `bo_n = 1` → 74LS245 cách ly, testbench được phép drive bus.
  - `bo_n = 0` → 74LS245 bật, testbench phải thả bus.
- `bo_n = 0` và bên ngoài drive bus khác với B tạo tranh chấp bus; không được dùng làm stimulus hợp lệ.
- Test exhaustive 256 giá trị phải dùng vòng lặp `0..255`, không dùng một vài mẫu đại diện.
- Test hold phải đổi bus sang bit-complement để chứng minh register không nạp lại dữ liệu.
- Test opposing pairs phải kiểm tra từng bit, không chỉ kiểm tra whole-byte equality.