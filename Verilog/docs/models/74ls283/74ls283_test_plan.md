# Test plan: `SN74LS283`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS283 (TI, PDIP-16).
- **Chức năng / hàm logic:** Bộ cộng nhị phân đầy đủ 4 bit; cộng hai toán hạng `A[4:1]`, `B[4:1]` và carry-in `c0`, cho tổng `s[4:1]` và carry-out `c4`.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `c0→s`, `A/B→s`, `c0→c4`, `A/B→c4`: các giá trị typ/max __. Điều kiện đo: __.
- **Phạm vi:** Kết quả cộng và carry-out cho các tổ hợp đầu vào, độ trễ mô phỏng theo đường truyền. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** Module không ghi số chân vật lý. Các cổng logic: `c0`, `a1–a4`, `b1–b4` → `s1–s4`, `c4`. Số chân vật lý và chân nguồn cần đối chiếu datasheet.