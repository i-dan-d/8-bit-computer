# Test plan: `SN74LS245`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS245 (TI, PDIP-20).
- **Chức năng / hàm logic:** Bộ đệm/thu phát bus hai chiều 8 bit; `dir=1` truyền A→B, `dir=0` truyền B→A; `ce_n=1` cách ly hai bus ở trạng thái trở kháng cao.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** Giá trị truyền và chuyển trạng thái trở kháng cao/thấp: __. Điều kiện đo: __.
- **Phạm vi:** Hướng truyền, enable, cách ly/`z`, độ trễ mô phỏng và tranh chấp bus nếu được đưa vào test. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** `dir=1`; nhóm A: `a1=2`, `a2=3`, `a3=4`, `a4=5`, `a5=6`, `a6=7`, `a7=8`, `a8=9`; `GND=10`; nhóm B: `b8=11`, `b7=12`, `b6=13`, `b5=14`, `b4=15`, `b3=16`, `b2=17`, `b1=18`; `ce_n=19`, `VCC=20`.