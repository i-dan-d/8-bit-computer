# Test plan: `SN74LS139`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS139 (TI, PDIP-16).
- **Chức năng / hàm logic:** 2 bộ giải mã 2-đến-4 độc lập, đầu ra tích cực mức thấp; mỗi bộ được cho phép khi chân `e_n` tương ứng ở mức `0`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Chức năng giải mã của cả hai nửa, enable tích cực thấp, đầu ra tích cực thấp, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** Nửa 1: `e_n1=1`, `a1=2`, `b1=3`, `o1_1=4`, `o1_2=5`, `o1_3=6`, `o1_4=7`; `GND=8`. Nửa 2: `o2_4=9`, `o2_3=10`, `o2_2=11`, `o2_1=12`, `b2=13`, `a2=14`, `e_n2=15`; `VCC=16`.