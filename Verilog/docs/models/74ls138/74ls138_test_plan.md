# Test plan: `SN74LS138`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS138 (TI, PDIP-16).
- **Chức năng / hàm logic:** Bộ giải mã 3-đến-8; đầu ra tích cực mức thấp. Cho phép khi `e3=1`, `e_n1=0` và `e_n2=0`; khi bị vô hiệu hóa, mọi đầu ra ở mức `1`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Chức năng giải mã, các ngõ cho phép, đầu ra tích cực thấp, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `a1=1`, `a2=2`, `a3=3`, `e_n1=4`, `e_n2=5`, `e3=6`; `o_n8=7`, `GND=8`, `o_n7=9`, `o_n6=10`, `o_n5=11`, `o_n4=12`, `o_n3=13`, `o_n2=14`, `o_n1=15`, `VCC=16`.