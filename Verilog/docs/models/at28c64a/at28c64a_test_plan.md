# Test plan: `AT28C64A`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** AT28C64A (Atmel; package cần xác nhận theo linh kiện sử dụng).
- **Chức năng / hàm logic:** EEPROM 8K × 8 trong model; 13 đường địa chỉ, bus dữ liệu hai chiều 8 bit, điều khiển đọc/ghi bằng `ce_n`, `oe_n`, `we_n`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `T_ACC`, `T_CE`, `T_OE`, `T_DF`, `T_OH`: các giá trị __. Điều kiện đo: __.
- **Phạm vi:** Đọc/ghi theo điều kiện điều khiển của model, dữ liệu và địa chỉ, bus ba trạng thái và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn, độ bền ghi/xóa.
- **Pin map:** `nc=1`; `a13=2`, `a8=3`, `a7=4`, `a6=5`, `a5=6`, `a4=7`, `a3=8`, `a2=9`, `a1=10`; `q1=11`, `q2=12`, `q3=13`; `a12=23`, `a10=24`, `a9=25`; `we_n=27`, `oe_n=22`, `ce_n=20`; `q4=15`, `q5=16`, `q6=17`, `q7=18`, `q8=19`, `a11=21`. Chân nguồn không được khai báo trong model.