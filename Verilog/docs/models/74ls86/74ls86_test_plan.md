# Test plan: `SN74LS86`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS86 (TI, PDIP-14).
- **Chức năng / hàm logic:** 4 cổng XOR độc lập; `Y = A XOR B`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Hành vi logic 4 cổng XOR, `x` và `z`, độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** cổng 1 `a1=1`, `b1=2`, `y1=3`; cổng 2 `a2=4`, `b2=5`, `y2=6`; cổng 3 `a3=9`, `b3=10`, `y3=8`; cổng 4 `a4=12`, `b4=13`, `y4=11`; `GND=7`, `VCC=14`.