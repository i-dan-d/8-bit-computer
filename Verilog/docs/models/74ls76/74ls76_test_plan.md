# Test plan: `sn74ls76a` (2 flip-flop JK kích cạnh xuống, có Preset/Clear)

**Phiên bản:** 1.0 · **Ngày:** 28/12/2026 · **Trạng thái:** chưa chạy

## Thông tin chung

- **Linh kiện:** SN74LS76A (TI, PDIP-16).
- **Chức năng / hàm logic:** 2 flip-flop JK kích cạnh xuống (`negedge C`), mỗi flip-flop có Preset (`S_n`) và Clear (`R_n`) bất đồng bộ tích cực mức thấp. Khi cả `S_n` và `R_n` cùng ở mức `0`, đầu ra trong model là `x`.
- **Datasheet:** *(cần bổ sung mã datasheet và ngày phát hành/cập nhật từ PDF của TI)*
- **Timing:** `tPLH` typ `__ ns`, max `__ ns`; `tPHL` typ `__ ns`, max `__ ns`. Điều kiện đo: *(cần đối chiếu `VCC`, nhiệt độ, `RL`, `CL` trong PDF của TI)*.
- **Phạm vi:** Hành vi JK theo cạnh xuống, Preset/Clear bất đồng bộ, trạng thái không hợp lệ (`S_n=0, R_n=0`), `x`/`z` và độ trễ mô phỏng. **Không kiểm tra:** mức điện áp, dòng điện, nguồn.
- **Pin map:** *(Module chưa ghi số chân vật lý; cần đối chiếu datasheet TI cho PDIP-16)*
  - FF1: `J1`, `C1`, `K1`, `S_n1`, `R_n1` → `Q1`, `Q_n1`
  - FF2: `J2`, `C2`, `K2`, `S_n2`, `R_n2` → `Q2`, `Q_n2`
  - Chân nguồn (`VCC`, `GND`): cần đối chiếu datasheet (không có port trong model).
- **Bảng chức năng mỗi flip-flop:**
  - `S_n=0, R_n=1` → `Q=1, Q_n=0` (Preset bất đồng bộ, không phụ thuộc `C`, `J`, `K`).
  - `S_n=1, R_n=0` → `Q=0, Q_n=1` (Clear bất đồng bộ, không phụ thuộc `C`, `J`, `K`).
  - `S_n=0, R_n=0` → `Q=x, Q_n=x` (trạng thái không hợp lệ trong model).
  - `S_n=1, R_n=1`, tại cạnh xuống `C` (`1 → 0`):
    - `(J, K) = (0, 0)` → giữ nguyên `Q, Q_n` (Hold).
    - `(J, K) = (0, 1)` → `Q=0, Q_n=1` (Reset).
    - `(J, K) = (1, 0)` → `Q=1, Q_n=0` (Set).
    - `(J, K) = (1, 1)` → đảo trạng thái `Q, Q_n` (Toggle).

## Test case

- **L76-010 (Preset và Clear bất đồng bộ):** Giữ `C` cố định, lần lượt kích `S_n=0, R_n=1` (mong đợi `Q=1, Q_n=0`) rồi `S_n=1, R_n=0` (mong đợi `Q=0, Q_n=1`) khi `(J, K)` mang các giá trị khác nhau. Lặp cho cả FF1 và FF2 (không được làm thay đổi FF còn lại).
- **L76-011 (Bảng chức năng JK tại cạnh xuống `C`):** Giữ `S_n=1, R_n=1`. Lần lượt thử đủ 4 chế độ trên cả FF1 và FF2:
  - Set: `(J, K) = (1, 0)` → sau cạnh xuống `C`, `Q=1, Q_n=0`.
  - Hold: `(J, K) = (0, 0)` → giữ nguyên `Q=1, Q_n=0`.
  - Reset: `(J, K) = (0, 1)` → `Q=0, Q_n=1`.
  - Toggle: `(J, K) = (1, 1)` → đảo liên tiếp 2 cạnh xuống `C` (`0 → 1 → 0`).
- **L76-012 (Xác nhận không chốt ở cạnh lên và mức ổn định):** Giữ `S_n=1, R_n=1`, đặt `(J, K) = (1, 1)`. Đổi `C` từ `0 → 1` (cạnh lên) và thay đổi `J, K` khi `C` đang giữ mức `1` hoặc `0`. Mong đợi: `Q, Q_n` không thay đổi.
- **L76-020 (Trạng thái không hợp lệ và `x`/`z`):**
  - Đặt `S_n=0, R_n=0` → mong đợi `Q=x, Q_n=x` (dùng so sánh tuyệt đối `!==`).
  - Từ trạng thái `S_n=0, R_n=0`, nhả về `S_n=1, R_n=1` rồi kích `S_n=1, R_n=0` để xác nhận mạch thoát được khỏi `x` về trạng thái xác định (`Q=0, Q_n=1`).
  - Áp `x` hoặc `z` vào `J, K` khi `S_n=1, R_n=1` và tạo cạnh xuống `C` → kiểm tra không gây ảnh hưởng sang FF còn lại.
- **L76-030 (Zero-delay):** Instance không đặt tham số delay; thực hiện Clear, Set và Toggle trên cả 2 FF, kiểm tra sau `1 ps` (`#0.001`). Mong đợi: `Q` và `Q_n` đã đổi đúng trạng thái.
- **L76-040 (`tPLH` / `tPHL` từ `C` xuống `Q, Q_n`):** Từ cạnh xuống `C` (`t0`), kiểm tra trước mốc delay `0.1 ns` (`Q` còn giá trị cũ) và sau mốc delay `0.1 ns` (`Q` đã đổi sang giá trị mới) với cả typ và max *(điền số cụ thể sau khi đối chiếu PDF)*.
- **L76-041 (`tPLH` / `tPHL` từ `S_n`, `R_n`):** Kiểm tra thời gian trễ khi kéo `S_n` xuống `0` (Preset) và `R_n` xuống `0` (Clear) trước/sau mốc delay `0.1 ns` *(nếu model có khai báo path delay riêng cho `S_n`, `R_n`)*.
- **L76-050 (Kiểm tra độc lập 2 FF / Chia tần số):** Cho `J=K=1, S_n=R_n=1` trên FF1 để chia đôi tần số `C1`, còn FF2 giữ ở chế độ Hold (`J2=K2=0`) hoặc Reset ngược lại. Mong đợi: FF1 đảo trạng thái đều theo mỗi cạnh xuống `C1` trong khi FF2 không bị nhiễu.

## Tiêu chí đóng

- [ ] Biên dịch sạch, không cảnh báo.
- [ ] Mọi test pass, `0 errors`, dòng cuối `PASS`.
- [ ] Pin map vật lý (PDIP-16), mã datasheet và giá trị timing đã đối chiếu với PDF của TI.
- [ ] Log lưu lại, mã commit ghi vào bảng kết quả.

## Kết quả

| Mã test | Trạng thái | Ngày | Đường dẫn log | Mã commit |
| :--- | :--- | :--- | :--- | :--- |
| L76-010 | chưa chạy | | | |
| L76-011 | chưa chạy | | | |
| L76-012 | chưa chạy | | | |
| L76-020 | chưa chạy | | | |
| L76-030 | chưa chạy | | | |
| L76-040 | chưa chạy | | | |
| L76-041 | chưa chạy | | | |
| L76-050 | chưa chạy | | | |

## Ghi chú

- Cần cập nhật lại số chân vật lý trong comment port của file RTL `sn74ls76a.v` sau khi đối chiếu datasheet TI (chú ý `SN74LS76A` có vị trí chân nguồn `VCC`/`GND` khác chuẩn thông thường của họ 74xx).
- Khi test `L76-020` có giá trị `x`, bắt buộc dùng toán tử so sánh tuyệt đối (`!==` hoặc `===`) trong testbench.