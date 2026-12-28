Test plan: sn74ls02 (4 cổng NOR 2 đầu vào)
Phiên bản 1.0 · 25/12/2026 · Trạng thái: chưa chạy
Thông tin chung
• Linh kiện: SN74LS02N (TI, PDIP-14). Hàm logic: Y = NOT (A OR B).
• Datasheet: SDLS027, December 1983, revised March 1988.
• Timing (VCC = 5 V, 25 °C, CL = 15 pF): tPLH typ 10 ns, max 15 ns; tPHL typ 10 ns, max 15 ns. Điều kiện CL và RL cần đối chiếu lại trong PDF của TI.
• Phạm vi: hành vi logic 4 cổng NOR, x và z, độ trễ. Không kiểm tra: mức điện áp, dòng, nguồn.
• Pin map: cổng 1 a=2 b=3 y=1; cổng 2 a=5 b=6 y=4; cổng 3 a=8 b=9 y=10; cổng 4 a=11 b=12 y=13. GND = 7, VCC = 14 (không có port trong model). Đầu ra y của cổng 1 là chân 1.
• Bảng chức năng mỗi cổng: (A,B) = 00 cho Y = 1; 01, 10, 11 cho Y = 0. Giá trị kiểm soát của NOR là 1 (khác NAND, nơi giá trị kiểm soát là 0), nên bảng x và z đảo so với 74LS00.
Test case
• L02-010: bảng chân lý từng cổng. Với mỗi cổng 1 đến 4, đặt (A,B) = 00, 01, 10, 11, các cổng khác giữ (0,0). Mong đợi: Y = 1, 0, 0, 0. 16 checks. Bảng tra viết tay trong testbench (chỉ số {a,b}, mã 4’b0001), không dùng biểu thức của model.
• L02-011: duyệt 256 vector. 8 đầu vào đếm từ 0 đến 255, kiểm tra cả 4 đầu ra mỗi vector (1024 checks). Mong đợi: mọi Y khớp; log ghi số vector đúng 256/256 (đếm theo vector, không đếm theo cổng).
• L02-020: x và z ở đầu vào, áp lần lượt lên từng cổng, các cổng khác (0,0). Giá trị kiểm soát là 1, nên (1,x), (x,1), (1,z), (z,1) cho Y = 0; còn (0,x), (x,0), (x,x), (0,z), (z,0), (z,z) cho Y = x. Dùng so sánh !==.
• L02-030: zero-delay. Instance không đặt tham số; đổi (0,0) thành (1,0) rồi ngược lại, kiểm tra cả 4 cổng sau 1 ps (#0.001). Không để #STEP trong vòng kiểm tra. Mong đợi: Y đã đổi.
• L02-040: tPLH. Y chuyển 0 lên 1 khi (1,0) đổi thành (0,0). Kiểm tra tại t0 + 10 ns trừ 0,1 ns (Y còn 0) và tại t0 + 10 ns cộng 0,1 ns (Y là 1). Lặp 4 cổng, sau đó chạy lại với 15 ns (max).
• L02-041: tPHL. Y chuyển 1 xuống 0 khi (0,0) đổi thành (1,0). Kiểm tra tại 10 ns trừ 0,1 ns (Y còn 1) và 10 ns cộng 0,1 ns (Y là 0). Lặp 4 cổng, sau đó chạy lại với 15 ns (max).
• L02-042: xung hẹp. Xung đầu vào rộng 5 ns (ngắn hơn độ trễ) làm đầu vào quay lại trạng thái cũ trước khi hết độ trễ. Mong đợi: Y không đổi (độ trễ quán tính). Thử cả hai chiều: xung cao trên a khi (0,0), và xung thấp trên a khi (1,0).
• L02-050: NOR làm cổng đảo. Nối A và B của mỗi cổng vào cùng một dây, thử 4 cổng cùng lúc với giá trị khác nhau (ví dụ 4’b1010 cho 4’b0101) và x cho x. Giá trị khác nhau giữa các cổng giúp bắt lỗi nối nhầm đầu ra.
Tiêu chí đóng
• Biên dịch sạch, không cảnh báo.
• Mọi test pass, 0 errors, dòng cuối PASS.
• Pin map và giá trị timing đã đối chiếu với PDF của TI (bản trang Pin configuration và Switching characteristics).
• Log lưu lại, mã commit ghi vào bảng kết quả.
Kết quả (điền sau khi chạy)
Mỗi test điền: pass hoặc fail, ngày, đường dẫn log, mã commit.
• L02-010: PASSS.
• L02-011: chưa chạy.
• L02-020: chưa chạy.
• L02-030: chưa chạy.
• L02-040: chưa chạy.
• L02-041: chưa chạy.
• L02-042: chưa chạy.
• L02-050: chưa chạy.
Ghi chú
• Khuôn testbench dùng lại từ 74LS00: đổi hàm tham chiếu (giá trị kiểm soát là 1, kết quả 0), bảng tra (4’b0001), pin map và bảng x/z.
• Các cổng thừa trong phần cứng: đầu vào phải nối cố định (không nằm trong mô phỏng).
echo null > 74ls08/74ls08_test_plan.md 74ls76/74ls76_test_plan.md 74ls86/74ls86_test_plan.md 74ls138/74ls138_test_plan.md 74ls139/74ls139_test_plan.md 74ls157/74ls157_test_plan.md 74ls161/74ls161_test_plan.md 74ls173/74ls173_test_plan.md 74ls245/74ls245_test_plan.md 74ls273/74ls273_test_plan.md 74ls283/74ls283_test_plan.md cy62256_70pc/cy62256_70pc_test_plan.md at28c64a/at28c64a_test_plan.md 
for( %i in (74ls08 74ls76 74ls86 74ls138 74ls139 74ls157 74ls161 74ls173 74ls245 74ls273 74ls283 cy62256_70pc at28c64a)) do type nul > "%i\%i_test_plan.md"
