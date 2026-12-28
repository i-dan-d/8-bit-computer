# Test plan: `CY62256LL-70PC`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** CY62256LL-70PC (Cypress; package theo mã linh kiện).
- **Chức năng / hàm logic:** SRAM 32K × 8 trong model; 15 đường địa chỉ, bus dữ liệu hai chiều 8 bit, điều khiển đọc/ghi bằng `cs_n`, `oe_n`, `we_n`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `T_RC`, `T_AA`, `T_OHA`, `T_ACE`, `T_DOE`, `T_LZOE`, `T_HZOE`, `T_LZCE`, `T_HZCE`, `T_PU`, `T_PD`, `T_WC`, `T_SCE`, `T_AW`, `T_HA`, `T_SA`, `T_PWE`, `T_SD`, `T_HD`, `T_HZWE`, `T_LZWE`: các giá trị __. Điều kiện đo: __.
- **Phạm vi:** Đọc/ghi theo điều kiện điều khiển của model, dữ liệu và địa chỉ, bus ba trạng thái và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn, đặc tính điện của cell nhớ.
- **Pin map:** `a1=21`, `a2=23`, `a3=24`, `a4=25`, `a5=26`, `a6=1`, `a7=2`, `a8=3`, `a9=4`, `a10=5`, `a11=6`, `a12=7`, `a13=8`, `a14=9`, `a15=10`; `q1=11`, `q2=12`, `q3=13`, `q4=15`, `q5=16`, `q6=17`, `q7=18`, `q8=19`; `cs_n=20`, `oe_n=22`, `we_n=27`. Chân nguồn không được khai báo trong model.