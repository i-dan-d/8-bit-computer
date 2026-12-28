# Test plan: `SN74LS76A`

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** Chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS76A (TI, PDIP-16).
- **Chức năng / hàm logic:** 2 flip-flop JK kích cạnh xuống, mỗi flip-flop có preset và clear bất đồng bộ tích cực mức thấp; khi cả hai cùng tích cực, đầu ra là `x` trong model.
- **Datasheet:** *(bạn bổ sung)*
- **Timing:** `tPLH` typ __, max __; `tPHL` typ __, max __. Điều kiện đo: __.
- **Phạm vi:** Hành vi JK theo cạnh xuống, preset/clear, trạng thái không hợp lệ trong model và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** Module không ghi số chân vật lý. Các cổng logic: FF1 `J1`, `C1`, `K1`, `S_n1`, `R_n1` → `Q1`, `Q_n1`; FF2 `J2`, `C2`, `K2`, `S_n2`, `R_n2` → `Q2`, `Q_n2`. Số chân vật lý và chân nguồn cần đối chiếu datasheet.