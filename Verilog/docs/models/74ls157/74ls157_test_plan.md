# Test plan: `SN74LS157`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS157 (TI, PDIP-16).
- **Chức năng / hàm logic:** 4 bộ chọn 2-đến-1 dùng chung `s`; `s=0` chọn nhóm `a`, `s=1` chọn nhóm `b`. `e_n=1` buộc các đầu ra về `0`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Chọn dữ liệu trên cả 4 kênh, enable tích cực thấp, `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `s=1`; kênh 1 `a1=2`, `b1=3`, `za=4`; kênh 2 `a2=5`, `b2=6`, `zb=7`; `GND=8`; kênh 3 `zc=9`, `b3=10`, `a3=11`; kênh 4 `zd=12`, `b4=13`, `a4=14`; `e_n=15`, `VCC=16`.