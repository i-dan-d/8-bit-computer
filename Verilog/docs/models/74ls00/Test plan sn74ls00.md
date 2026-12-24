Test plan: sn74ls00                      v1.0   21/12/2026
Linh kiện: SN74LS00N (TI), datasheet DLS025B − DECEMBER 1983 − REVISED OCTOBER 2003 | (VCC = 5 V, 25 °C, RL = 2 kΩ, CL = 15 pF): tPLH typ 9 ns, max 15 ns; tPHL typ 10 ns, max 15 ns.
Phạm vi: hành vi logic 4 cổng NAND, x/z, độ trễ. Không kiểm tra: mức điện áp, dòng, nguồn.
Pin map: cổng1 a=1 b=2 y=3; cổng2 a=4 b=5 y=6; cổng3 a=9 b=10 y=8; cổng4 a=12 b=13 y=11

Test:
L00-010  Bảng chân lý từng cổng   (A,B)=00,01,10,11 -> Y=1,1,1,0
L00-011  Duyệt 256 vector         4 đầu ra luôn khớp bảng tra; cổng độc lập nhau (L00-012)
L00-020  x và z ở đầu vào         (0,x)->1; (1,x),(x,x),(1,z)->x
L00-030  Zero-delay               Y đúng sau 1 ps
L00-040  Timing                   Y đổi sau tPLH (typ 9, max 15 ns) và tPHL (typ 10, max 15 ns); xung hẹp bị lọc
L00-050  NAND làm cổng đảo        hai đầu vào nối chung: Y = NOT A

Tiêu chí đóng: biên dịch sạch; mọi test pass, 0 errors; pin map đã đối chiếu datasheet; log đã lưu.
Kết quả: bảng ID | pass/fail | ngày | commit.
Pass sn74ls00 model| Checks =        1093 | Errors = 0 | 24/12/2026 | sn74ls00_tb_basic.