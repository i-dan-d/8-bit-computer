# Test plan: `SN74LS273`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS273 (TI, PDIP-20).
- **Chức năng / hàm logic:** 8 flip-flop D kích cạnh lên dùng chung clock; `mr_n` xóa bất đồng bộ tích cực thấp.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Chốt dữ liệu theo cạnh lên, reset bất đồng bộ, độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `mr_n=1`, `q1=2`, `d1=3`, `d2=4`, `q2=5`, `q3=6`, `d3=7`, `d4=8`, `q4=9`, `GND=10`, `cp_clk=11`, `q5=12`, `d5=13`, `d6=14`, `q6=15`, `q7=16`, `d7=17`, `d8=18`, `q8=19`, `VCC=20`.