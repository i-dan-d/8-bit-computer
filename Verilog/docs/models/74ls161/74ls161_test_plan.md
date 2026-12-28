# Test plan: `SN74LS161`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS161 (TI, PDIP-16).
- **Chức năng / hàm logic:** Bộ đếm nhị phân đồng bộ 4 bit; `mr_n` xóa bất đồng bộ tích cực thấp, `pe_n` nạp song song đồng bộ tích cực thấp, `cet` và `cep` cho phép đếm; `tc` báo terminal count theo model.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Reset, nạp song song, đếm, enable, ngõ `tc` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `mr_n=1`, `cp_clk=2`, `d1=3`, `d2=4`, `d3=5`, `d4=6`, `cep=7`, `GND=8`, `pe_n=9`, `cet=10`, `q4=11`, `q3=12`, `q2=13`, `q1=14`, `tc=15`, `VCC=16`.