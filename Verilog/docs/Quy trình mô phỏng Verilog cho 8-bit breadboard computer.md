# Quy trình mô phỏng Verilog cho 8-bit breadboard computer

Tài liệu làm việc dài hạn · phiên bản 1.0 · 17/12/2026

## 1. Nguyên tắc chung

- Self-checking: testbench tự so sánh và tự báo PASS/FAIL. Không dùng việc ‘nhìn sóng’ làm bằng chứng pass.
- Không race: đổi input ở cạnh xuống của clock, kiểm tra output sau cạnh lên.
- Test plan trước, testbench sau. Spec lấy từ bảng chức năng của datasheet.
- Bottom-up: chip → block (theo sheet KiCad) → cụm trên bus chung → top-level. Kiến trúc và giao diện (port, tín hiệu bus và control) chốt top-down từ trước.
- Zero-delay trước, sau đó chạy lại với delay từ datasheet.
- Mọi kết quả pass phải có bằng chứng lưu lại (log, waveform) để sau này so với logic analyzer.
- Mô phỏng phải khớp schematic: tên net, tên chân, cực tính active-low giống KiCad.

## 2. Cấu trúc thư mục và quy ước

Thư mục:

- lib74ls/: model từng chip, một chip một file, tên file trùng tên module (ví dụ sn74ls173.v).
- rtl/: các block ghép từ chip (reg8.v, alu.v, ...).
- tb/: testbench (tb\_\<tên module>.v) và file dùng chung (tb\_common.vh: task check, biến đếm lỗi).
- sim/: script chạy (compile.do, run\_all.do hoặc script Python), log, waveform.
- docs/: test plan, pin map và ghi chú datasheet, lab log.

Quy ước code:

- \`timescale 1ns/1ps ở đầu mọi file thiết kế và testbench.
- ` default_nettype none ở đầu file,  `default\_nettype wire ở cuối file.
- Tên port chữ thường, hậu tố \_n cho active-low (oe\_n, g1\_n), đúng tên datasheet. Số chân ghi trong comment.
- Một tên port chỉ một cách viết trong cả thư viện (không lẫn oe\_n với CE\_N).
- Không copy-paste module chỉ khác tên (A, B). Làm một module tổng quát và instantiate nhiều lần.
- Model chip bám đúng datasheet, có parameter delay (tPD) mặc định bằng 0.
- Giữ dự án trong git, commit mỗi khi một module pass.

## 3. Quy trình cho một chip (lib74ls)

1. Đọc datasheet: pinout, bảng chức năng, cực tính active-low, thông số timing (tPD, setup, hold).
2. Viết test plan: mỗi dòng của bảng chức năng thành một test ID.
3. Viết model pin-accurate (tên port theo datasheet, số chân trong comment). Chip có trạng thái thì bắt đầu ở x.
4. Biên dịch sạch, không warning về port hoặc độ rộng bit.
5. Viết testbench self-checking: chip tổ hợp nhỏ thì duyệt hết tổ hợp, chip tuần tự thì theo bảng chức năng.
6. Chạy và đọc log: có dòng PASS, 0 lỗi.
7. Thêm test âm (xem mục 9).
8. Commit và đánh dấu pass trong test plan.

## 4. Quy trình cho một block (một sheet KiCad)

1. Chốt giao diện: port, hướng, độ rộng, cực tính, khớp tên net trong KiCad.
2. Viết test plan cho block: chức năng, trạng thái khởi động, tình huống bị cấm.
3. Viết block bằng cách instantiate các model chip (structural), đúng như schematic.
4. Tùy chọn: viết thêm bản behavioral làm golden model, chạy cùng testbench để so với bản structural.
5. Viết testbench self-checking theo mẫu ở mục 6.
6. Chạy zero-delay, sửa đến khi 0 lỗi.
7. Chạy lại với delay datasheet (mục 12).
8. Đóng module theo tiêu chí ở mục 10.

## 5. Tích hợp cụm trên bus chung

1. Bus là net tri-state. Mọi nguồn lái bus (kể cả testbench) đều qua tri-state có enable riêng, không dùng force.
2. Tích hợp từng cụm ngay khi xong, ví dụ A + B + ALU, sau đó MAR + RAM.
3. Có test cố ý bật hai nguồn cùng lúc, mong đợi x.
4. Có test bus nổi (không ai lái), mong đợi z, và xem module nào đọc phải giá trị z.
5. Quyết định cách xử lý các bit bus không dùng (ví dụ PC chỉ lái 4 bit thấp).
6. Với cụm có control, để testbench lái control bằng tay (giống DIP switch) trước khi có control logic thật.

## 6. Mẫu testbench self-checking

- Clock: chu kỳ cố định, bắt đầu ở 0.
- Reset: chuỗi khởi động từ x, kiểm tra trạng thái sau reset.
- Stimulus: đổi input ở cạnh xuống của clock, qua các task (ví dụ load, read, clear). Không dùng #delay cố định gần cạnh clock.
- Check: so sánh output với giá trị mong đợi ngay sau cạnh lên. Task check in rõ tên test, giá trị thực và giá trị mong đợi.
- Reference model: biến expected cập nhật theo luật của chip hoặc block, so sánh mỗi chu kỳ.
- Đếm lỗi: biến errors tăng mỗi lần check sai.
- Watchdog: timeout để testbench không chạy mãi.
- Kết thúc: in PASS khi errors bằng 0, ngược lại in FAIL kèm số lỗi.
- Waveform và log: lưu cho mọi lần chạy để xem khi FAIL.

## 7. Kiểm tra bus, x và z

- x trên bus nghĩa là xung đột giữa hai nguồn hoặc đọc register chưa khởi tạo. z nghĩa là không ai lái bus.
- Verilog-2001: `^bus === 1'bx` đúng khi có bit x hoặc z. Muốn phân biệt, kiểm tra từng bit bằng `=== 1'bx` và `=== 1'bz`.
- SystemVerilog (nếu phiên bản ModelSim hỗ trợ): `$isunknown` và assertion.
- Tách enable của bus driver trong testbench khỏi tín hiệu load của DUT.
- Cho register bắt đầu ở x để lộ chỗ thiếu reset.

## 8. Mẫu dữ liệu test

- 0x00, 0xFF, 0xAA, 0x55.
- Walking one (0x01, 0x02, ..., 0x80) và walking zero.
- Nạp giá trị mới khi chưa clear để chứng minh ghi đè.
- Không dùng việc nạp 0 ngay sau clear làm bằng chứng load hoạt động.
- Phân biệt 8’d55 (là 0x37) với 8’h55.
- Chip 4 bit tổ hợp: duyệt hết. Block 8 bit: giá trị biên cộng với ngẫu nhiên có seed cố định.

## 9. Checklist theo loại cell

Kiểm tra lại bảng chức năng datasheet trước khi viết test.

- Cổng (00, 02, 04, 08, 86): toàn bộ tổ hợp đầu vào.
- Register (173, 273): reset từ x, load khi cả hai enable thấp, giữ khi một enable cao, clear bất đồng bộ, clear đè load, output tri-state khi M/N không thấp (173), giữ khi D đổi mà không có cạnh clock.
- Transceiver 245: OE tắt thì cả hai phía ở z, kiểm tra cả hai hướng DIR, không lái hai phía cùng lúc.
- Counter 161: clear, load đồng bộ, đếm với ENP/ENT, carry ở 15, wrap từ 15 về 0.
- Adder 283: duyệt hết 4 bit A, B và Cin, kiểm tra carry. Với ALU 8 bit: carry nối giữa hai chip, ngữ nghĩa carry khi trừ (carry bằng 1 nghĩa là không mượn), cờ zero.
- Mux 157, decoder 138/139: mọi tổ hợp select và enable, kiểm tra output khi inactive.
- Bộ nhớ (SRAM, EEPROM): đọc/ghi mọi địa chỉ dùng được, địa chỉ thừa nối cố định, chu kỳ ghi theo timing (WE không glitch, setup/hold), EEPROM nạp bằng $readmemh từ file hex.
- Clock và control: gating HLT không tạo xung cụt, step counter wrap về T0, microcode so với bảng control word do script sinh.

## 10. Tiêu chí đóng module (Definition of Done)

- Biên dịch sạch, không warning.
- Mọi dòng trong test plan ở trạng thái pass.
- Testbench self-checking, 0 lỗi, có kiểm tra x/z và test âm.
- Đã chạy lại với delay datasheet (nếu module có timing quan trọng).
- Log và waveform được lưu, đã commit.
- Datasheet check cho linh kiện thật pass (pinout, mức logic, tri-state, timing). Sau đó mới đặt linh kiện cho module.
- Chuẩn bị sẵn điểm đo và tên tín hiệu để so với logic analyzer.

## 11. Regression và lint

- Một script biên dịch tất cả (vlog) và chạy từng testbench ở chế độ dòng lệnh (vsim -c, run -all), đọc dòng PASS/FAIL, in bảng tổng và thoát với mã lỗi (quit -code).
- Chạy trước mỗi commit và sau mỗi lần sửa thư viện chip.
- Lint: vlog -lint nếu ModelSim hỗ trợ, hoặc Verilator --lint-only -Wall.
- Coverage (statement, branch, toggle) nếu phiên bản hỗ trợ. Toggle coverage cho biết mọi bit bus đã đổi cả hai chiều.

## 12. Chạy lại với delay (timing pass)

- Mỗi model có parameter delay. Chạy lại các test tích hợp với giá trị datasheet.
- Tìm glitch, xung bị cắt (runt) khi gating clock bằng HLT, vi phạm setup/hold, control signal đổi quanh cạnh clock, thời gian truy cập của EEPROM và SRAM.
- Chạy cả giá trị typical và max.

## 13. Đối chiếu với phần cứng

1. Capture bằng logic analyzer (Sigrok): bus trong một lần, control trong lần khác, dùng clock làm tham chiếu chung.
2. So với waveform mô phỏng cùng tình huống.
3. Ghi lab log cho mỗi module: dự đoán, mô phỏng, kết quả đo, chỗ lệch, nguyên nhân, bài học.
4. Nếu lệch, kiểm tra: input nổi, xung đột bus, thiếu tụ decoupling, dây lỏng, delay.

## 14. Thứ tự mô phỏng đã chốt

Giai đoạn 1: Datapath

1. ALU (283 + 8 cổng XOR + 245) và tích hợp A + B + ALU trên bus.
2. Flags register (tùy chọn, nếu có lệnh nhảy có điều kiện).
3. Output register.

Giai đoạn 2: Lưu trữ và địa chỉ

4. PC (161 + 245).
5. MAR + RAM, chế độ Run.
6. Đường nạp chương trình (Program mode: mux 157, DIP switch, nút ghi).
7. Instruction Register.

Giai đoạn 3: Control

8. Logic clock (chọn manual/auto, CLR, gating HLT; 555 chỉ là nguồn clock hành vi).
9. Step counter và decode (chốt số bước thật, test wrap).
10. Microcode và EEPROM (script Python sinh file hex dùng chung).

Giai đoạn 4: Tích hợp

11. Top-level chạy chương trình thật và các chương trình biên (255 + 1, phép trừ, kết quả bằng 0), dùng assertion và timeout.
12. Display decode và 7-seg (tùy chọn).
13. Chạy lại tích hợp với delay datasheet.

Register A và B đã mô phỏng bản đầu, cần nâng lên chuẩn mới (gộp thành reg8, testbench self-checking) theo mục 3 và 4.

## 15. Lỗi đã gặp (bài học)

- Port của model và nơi instantiate khác nhau (DIR/CE\_N so với dir/oe\_n): file không biên dịch. Đọc log biên dịch trước khi tin kết quả pass.
- Race: stimulus đổi cùng thời điểm với cạnh clock.
- Pass bằng mắt qua $monitor không phải bằng chứng.
- Test vô hiệu: nạp 0 ngay sau clear.
- Nhãn $monitor sai, dòng code chết bị ghi đè.
- Hai module và hai testbench trùng lặp chỉ khác tên (A, B).
- Symbol KiCad một cổng khiến BOM đếm cổng như chip. Số chip thật bằng số cổng chia số cổng mỗi chip. Tụ decoupling và dòng nguồn tính theo chip thật.

## 16. Mẫu test plan

- Cột gợi ý: ID, mục tiêu, điều kiện, kết quả mong đợi, nguồn (datasheet hoặc spec), trạng thái.
- Ví dụ: REG-003, giữ giá trị khi load tắt, bus đổi giá trị, Q không đổi, bảng chức năng 173, pass.
