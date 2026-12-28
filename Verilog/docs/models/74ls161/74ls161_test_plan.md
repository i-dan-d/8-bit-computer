# Test plan: `sn74ls161a` (Bộ đếm nhị phân đồng bộ 4 bit, modulo-16)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS161A (Motorola, PDIP-16 / N suffix).
- **Chức năng / hàm logic:** Bộ đếm nhị phân đồng bộ 4 bit (modulo-16). `mr_n` xóa bất đồng bộ tích cực mức thấp; `pe_n` nạp song song đồng bộ tích cực mức thấp; `cet` và `cep` cho phép đếm (cùng ở mức `1`); `tc` báo terminal count (`tc = cet · q1 · q2 · q3 · q4`).
- **Datasheet:** Motorola – FAST AND LS TTL DATA (SN54/74LS160A–163A, pages 5-1 to 5-6).
- **Timing** (`VCC = 5.0 V`, `TA = 25 °C`, `CL = 15 pF`):
  - *Clock (`CP`) → `TC`:* `tPLH` typ `20 ns`, max `35 ns`; `tPHL` typ `18 ns`, max `35 ns`.
  - *Clock (`CP`) → `Q`:* `tPLH` typ `13 ns`, max `24 ns`; `tPHL` typ `18 ns`, max `27 ns`.
  - *`CET` → `TC`:* `tPLH` typ `9.0 ns`, max `14 ns`; `tPHL` typ `9.0 ns`, max `14 ns`.
  - *`MR` → `Q`:* `tPHL` typ `20 ns`, max `28 ns`.
- **Phạm vi:** Reset bất đồng bộ (`mr_n`), nạp song song đồng bộ (`pe_n`), đếm modulo-16, điều khiển enable (`cep`, `cet`), ngõ ra `tc`, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:**
  - Điều khiển & xung nhịp: `mr_n = 1`, `cp_clk = 2`, `cep = 7`, `pe_n = 9`, `cet = 10`
  - Dữ liệu vào (song song): `d1 = 3` (LSB), `d2 = 4`, `d3 = 5`, `d4 = 6` (MSB)
  - Dữ liệu ra: `q1 = 14` (LSB), `q2 = 13`, `q3 = 12`, `q4 = 11` (MSB)
  - Báo tràn (Terminal Count): `tc = 15`
  - Nguồn: `GND = 8`, `VCC = 16` (không có port trong model).
- **Bảng chức năng tóm tắt:**
  - `mr_n = 0` → `Q = 4'b0000` (bất đồng bộ, không phụ thuộc `cp_clk`, `pe_n`, `cep`, `cet`).
  - `mr_n = 1`, cạnh lên `cp_clk` (`0 → 1`):
    - `pe_n = 0` → `Q = D` (nạp song song đồng bộ, ưu tiên hơn `cep`, `cet`).
    - `pe_n = 1, cep = 1, cet = 1` → `Q = Q + 1` (đếm tiến modulo-16, từ `15` quay về `0`).
    - `pe_n = 1` và (`cep = 0` hoặc `cet = 0`) → giữ nguyên `Q` (Hold).
  - Ngõ ra `tc = (cet && q4 && q3 && q2 && q1)` (không phụ thuộc `cep` và `pe_n`).

## Test case

- **L161-010 (Reset bất đồng bộ `mr_n`):** Nạp `Q = 4'b1010`. Giữ `cp_clk` cố định (cả mức `0` và `1`), kéo `mr_n` xuống `0`. Mong đợi: `{q4, q3, q2, q1}` lập tức về `4'b0000` và `tc = 0` (không chờ cạnh lên `cp_clk`).
- **L161-011 (Nạp song song đồng bộ `pe_n`):** Đặt `mr_n = 1, pe_n = 0`, đưa lần lượt `D = 4'b1010`, `4'b0101`, `4'b1111`, `4'b0000` (cố định `cep = 0, cet = 0` và `cep = 1, cet = 1` để kiểm tra ưu tiên). Mong đợi: `Q` chỉ đổi bằng `D` tại cạnh lên `cp_clk`, không đổi khi `cp_clk` đang giữ mức ổn định hoặc ở cạnh xuống.
- **L161-012 (Đếm tiến modulo-16 và quay vòng):** Reset về `4'b0000`, đặt `mr_n = 1, pe_n = 1, cep = 1, cet = 1`. Cấp 17 cạnh lên `cp_clk`. Mong đợi: `Q` tăng tuần tự `0 → 1 → ... → 15 → 0 → 1`. Tại `Q = 15 (4'b1111)`, `tc = 1`; tại tất cả các trạng thái `0..14`, `tc = 0`.
- **L161-013 (Hold khi `cep` hoặc `cet` bằng `0`):** Giữ `mr_n = 1, pe_n = 1`. Kiểm tra 3 tổ hợp `{cep, cet} = 2'b00, 2'b01, 2'b10` trong 2 cạnh lên `cp_clk`. Mong đợi: `Q` không đổi. Đặc biệt tại `Q = 4'b1111`: khi `cep = 0, cet = 1` thì `tc` vẫn bằng `1`; khi `cet = 0` thì `tc` phải bằng `0`.
- **L161-020 (`x` và `z` ở đầu vào):**
  - Khi đang Reset (`mr_n = 0`), áp `x` hoặc `z` lên `d1..d4`, `pe_n`, `cep`, `cet` → mong đợi `Q` vẫn giữ xác định `4'b0000` (dùng phép so sánh tuyệt đối `!==`).
  - Áp `x` hoặc `z` vào `d1..d4` khi đang nạp (`pe_n = 0`) tại cạnh lên `cp_clk` → kiểm tra ngõ ra phản ánh `x` và sau đó thoát được về `4'b0000` khi kéo `mr_n = 0`.
- **L161-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện Reset, Nạp `4'b1110`, đếm 2 xung lên (`14 → 15 → 0`), kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `Q` và `tc` đổi đúng.
- **L161-040 (`tPLH` / `tPHL` từ `CP` → `Q` và `CP` → `TC`):**
  - Tại cạnh lên `cp_clk` (`t0`), kiểm tra trước/sau mốc `± 0.1 ns` cho cả typ và max:
    - `CP → Q`: `tPLH = 13 / 24 ns`, `tPHL = 18 / 27 ns`.
    - `CP → TC` (chuyển `14 → 15` cho `tPLH` và `15 → 0` cho `tPHL`): `tPLH = 20 / 35 ns`, `tPHL = 18 / 35 ns`.
- **L161-041 (`tPLH` / `tPHL` từ `CET` → `TC` và `tPHL` từ `MR` → `Q`):**
  - Giữ `Q = 4'b1111`, đảo `cet` từ `0 → 1` (`tPLH`) và `1 → 0` (`tPHL`). Kiểm tra trước/sau mốc `9.0 ns` (typ) và `14 ns` (max) `± 0.1 ns`.
  - Giữ `Q = 4'b1111`, kéo `mr_n` xuống `0`. Kiểm tra `Q` chuyển về `4'b0000` tại trước/sau mốc `20 ns` (typ) và `28 ns` (max) `± 0.1 ns`.
- **L161-050 (Bắt lỗi đảo bit MSB/LSB khi ghép vào Program Counter 8-bit):** Nạp `D = 4'b0001` (`d1=1`), đếm 1 xung kiểm tra `Q = 4'b0010` (`q2=1`); sau đó nạp `D = 4'b1000` (`d4=1`), đếm 1 xung kiểm tra `Q = 4'b1001` (`q4=1, q1=1`). Đảm bảo thứ tự chân `d1..d4` và `q1..q4` không bị đấu ngược.

## Tiêu chí đóng

- [ ] Biên dịch sạch, không cảnh báo.
- [ ] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map, điều kiện đo và 4 bộ giá trị timing đã đối chiếu với datasheet Motorola (`SN54/74LS160A–163A`).
- [ ] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L161-010 | chưa chạy | | | |
| L161-011 | chưa chạy | | | |
| L161-012 | chưa chạy | | | |
| L161-013 | chưa chạy | | | |
| L161-020 | chưa chạy | | | |
| L161-030 | chưa chạy | | | |
| L161-040 | chưa chạy | | | |
| L161-041 | chưa chạy | | | |
| L161-050 | chưa chạy | | | |

## Ghi chú

- Lưu ý trong dự án máy tính 8-bit: `tc` chỉ phụ thuộc vào `cet` và `Q[3:0]`, **không phụ thuộc `cep`** — rất quan trọng nếu sau này nối tầng (cascade) 2 con `74LS161A`.
- Nếu model Verilog chưa tách `specparam` riêng cho `CP → Q` và `CP → TC`, cần ghi chú rõ đang dùng bộ trường hợp xấu nhất (`tPLH = 20/35 ns`, `tPHL = 18/35 ns`).