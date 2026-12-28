# Test plan: `SN74LS173`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS173 (TI, PDIP-16).
- **Chức năng / hàm logic:** Thanh ghi 4 bit kích cạnh lên; xóa bất đồng bộ tích cực cao `mr`; nạp khi cả `e1_n` và `e2_n` ở mức `0`; đầu ra ba trạng thái, được bật khi cả `oe1_n` và `oe2_n` ở mức `0`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Reset, nạp/giữ dữ liệu, điều khiển output-enable, trạng thái `z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `oe1_n=1`, `oe2_n=2`, `q1=3`, `q2=4`, `q3=5`, `q4=6`, `cp_clk=7`, `GND=8`, `e1_n=9`, `e2_n=10`, `d4=11`, `d3=12`, `d2=13`, `d1=14`, `mr=15`, `VCC=16`.