// =============================================================================
// tb_sn74ls00.v - Testbench tu kiem tra cho sn74ls00 (74LS00, 4 cong NAND)
// =============================================================================
// Thuc hien test plan "Test plan: sn74ls00" (ID L00-xxx).
// File nay dong thoi la KHUNG MAU cho testbench cua cac IC khac.
//
// Cau truc (giu nguyen khi dung lai):
//   1. Tham so            5. Mo hinh tham chieu (reference model)
//   2. Tin hieu           6. Task dung chung: kiem tra, dem loi, bao cao
//   3. DUT                7. Task cho tung test ID
//   4. Instance phu       8. Chuoi chay chinh + tong ket + watchdog
//
// Khi sao chep cho IC khac, chi doi:
//   - muc 2, 3, 4  : tin hieu va instance (them clock/reset neu IC tuan tu)
//   - muc 5        : mo hinh tham chieu (lay tu bang chuc nang datasheet)
//   - muc 7, 8     : danh sach test theo test plan cua IC do
//
// Nguyen tac (ap dung cho moi testbench):
//   * Tu kiem tra: so sanh tu dong, in PASS/FAIL, khong can nhin waveform.
//   * Gia tri mong doi lay tu nguon doc lap voi model (bang chuc nang), khong
//     chep lai bieu thuc cua model.
//   * So sanh bang === / !== de bat dung x va z.
//   * Doi dau vao tai thoi diem biet truoc, kiem tra sau mot khoang cho.
//   * Co dem so lan kiem tra (checks) va so loi (errors), co timeout.
//
// Cach chay:
//   Icarus : iverilog -g2005 -Wall -o sim.vvp sn74ls00.v tb_sn74ls00.v && vvp sim.vvp
//            (them -P tb_sn74ls00.TPLH=15 -P tb_sn74ls00.TPHL=15 de chay gia tri max;
//             them -DDUMP de ghi waveform VCD)
//   ModelSim: vlog sn74ls00.v tb_sn74ls00.v
//             vsim -c work.tb_sn74ls00 -GTPLH=15 -GTPHL=15 -do "run -all; quit -f"
//   Ket qua dat: dong cuoi "TB_SN74LS00: PASS (N checks, 0 errors)".
// =============================================================================

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls00;

    // ---- 1. Tham so ----------------------------------------------------------
    parameter TPLH    = 9;        // ns, datasheet: typ 9, max 15
    parameter TPHL    = 10;       // ns, datasheet: typ 10, max 15
    parameter VERBOSE = 0;        // 1 = in ca cac lan kiem tra dung
    parameter TIMEOUT = 100000;   // ns, thoi gian chay toi da

    localparam STEP   = 1;                     // ns, cho truoc khi kiem tra (zero-delay)
    localparam real EPS = 0.1;                 // ns, do lech quanh moc thoi gian
    localparam SETTLE = TPLH + TPHL + 20;      // ns, cho tin hieu on dinh (timing)

    // ---- 2. Tin hieu ---------------------------------------------------------
    reg  [3:0] a, b;              // dau vao; bit k-1 la cong k. Chua gan = x luc bat dau.
    wire [3:0] y;

    reg        inv_in;            // L00-050: NAND lam cong dao
    wire       inv_y;

    reg  [3:0] ta, tb;            // instance co do tre (L00-04x)
    wire [3:0] ty;

    integer checks, errors;       // bo dem toan cuc
    integer c0, e0;               // bo dem luc bat dau mot test ID

    // ---- 3. DUT chinh: khong tham so = zero-delay (cung la hoi quy L00-044) ----
    sn74ls00 dut (
        .a1(a[0]), .b1(b[0]), .y1(y[0]),
        .a2(a[1]), .b2(b[1]), .y2(y[1]),
        .a3(a[2]), .b3(b[2]), .y3(y[2]),
        .a4(a[3]), .b4(b[3]), .y4(y[3])
    );

    // ---- 4. Instance phu -------------------------------------------------------
    // Hai dau vao noi chung -> cong dao. Dau ra khong dung de ho.
    sn74ls00 dut_inv (
        .a1(inv_in), .b1(inv_in), .y1(inv_y),
        .a2(1'b0),   .b2(1'b0),   .y2(),
        .a3(1'b0),   .b3(1'b0),   .y3(),
        .a4(1'b0),   .b4(1'b0),   .y4()
    );

    // Instance co do tre theo datasheet.
    sn74ls00 #(.T_PLH(TPLH), .T_PHL(TPHL)) dut_t (
        .a1(ta[0]), .b1(tb[0]), .y1(ty[0]),
        .a2(ta[1]), .b2(tb[1]), .y2(ty[1]),
        .a3(ta[2]), .b3(tb[2]), .y3(ty[2]),
        .a4(ta[3]), .b4(tb[3]), .y4(ty[3])
    );

    // ---- 5. Mo hinh tham chieu -------------------------------------------------
    // Lay tu bang chuc nang datasheet: (H,H)->L; (L,X)->H; (X,L)->H.
    // Cac truong hop con lai (co x hoac z, khong co 0 kiem soat) -> x.
    function exp_nand;
        input va, vb;
        begin
            if (va === 1'b0 || vb === 1'b0)      exp_nand = 1'b1;
            else if (va === 1'b1 && vb === 1'b1) exp_nand = 1'b0;
            else                                  exp_nand = 1'bx;
        end
    endfunction

    // ---- 6. Task dung chung ------------------------------------------------------
    // Kiem tra mot bit. Dung cho tung gia tri rieng le va cho phan timing.
    task check_bit;
        input [8*8:1] id;
        input integer gate;
        input         expv;
        input         actv;
        begin
            checks = checks + 1;
            if (actv !== expv) begin
                errors = errors + 1;
                $display("[FAIL] %0s gate %0d: exp=%b got=%b @%0t ps", id, gate, expv, actv, $time);
            end else if (VERBOSE)
                $display("[ ok ] %0s gate %0d: %b", id, gate, actv);
        end
    endtask

    // Kiem tra ca 4 cong cua DUT chinh theo mo hinh tham chieu.
    task check_vec;
        input [8*8:1] id;
        integer k;
        begin
            for (k = 0; k < 4; k = k + 1) begin
                checks = checks + 1;
                if (y[k] !== exp_nand(a[k], b[k])) begin
                    errors = errors + 1;
                    $display("[FAIL] %0s gate %0d: a=%b b=%b exp=%b got=%b @%0t ps",
                             id, k+1, a[k], b[k], exp_nand(a[k], b[k]), y[k], $time);
                end else if (VERBOSE)
                    $display("[ ok ] %0s gate %0d: a=%b b=%b y=%b", id, k+1, a[k], b[k], y[k]);
            end
        end
    endtask

    // Moi test ID mo dau bang begin_test va ket thuc bang end_test:
    // log co dong ket qua rieng, dung de dien bang ket qua trong test plan.
    task begin_test;
        input [8*8:1] id;
        begin
            c0 = checks;
            e0 = errors;
        end
    endtask

    task end_test;
        input [8*8:1] id;
        begin
            $display("[%0s] %0s: %0d checks, %0d errors",
                     (errors == e0) ? "PASS" : "FAIL", id, checks - c0, errors - e0);
        end
    endtask

    // ---- 7. Cac test (moi task = mot hoac mot nhom test ID) --------------------
    // L00-010: bang chan ly tung cong. Bang tra viet tay, doc lap voi model.
    task t_truth_table;
        reg [3:0] tt;             // chi so {a,b}: 00->1, 01->1, 10->1, 11->0
        integer k, gg;
        begin
            tt = 4'b0111;
            for (gg = 0; gg < 4; gg = gg + 1)
                for (k = 0; k < 4; k = k + 1) begin
                    a = 4'b0000; b = 4'b0000;          // cong khac giu (0,0)
                    a[gg] = k[1]; b[gg] = k[0];
                    #STEP;
                    check_bit("L00-010", gg+1, tt[k], y[gg]);
                end
        end
    endtask

    // L00-011: duyet het 2^8 = 256 vector, kiem tra ca 4 dau ra moi vector.
    task t_exhaustive;
        integer n;
        begin
            for (n = 0; n < 256; n = n + 1) begin
                {b, a} = n[7:0];
                #STEP;
                check_vec("L00-011");
            end
        end
    endtask

    // L00-012: do lap giua cac cong. Khong dung bieu thuc cua model:
    // dau ra mong doi viet truc tiep theo tung cong.
    task t_independence;
        integer gg, k;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                // Nen toan 0 (moi y = 1), chi cong gg co hai dau vao = 1 -> chi y[gg] = 0.
                a = 4'b0000; b = 4'b0000; #STEP;
                a[gg] = 1'b1; b[gg] = 1'b1; #STEP;
                for (k = 0; k < 4; k = k + 1)
                    check_bit("L00-012", k+1, (k == gg) ? 1'b0 : 1'b1, y[k]);
                // Nen toan 1 (moi y = 0), cong gg doi mot dau vao ve 0 -> chi y[gg] = 1.
                a = 4'b1111; b = 4'b1111; #STEP;
                a[gg] = 1'b0; #STEP;
                for (k = 0; k < 4; k = k + 1)
                    check_bit("L00-012", k+1, (k == gg) ? 1'b1 : 1'b0, y[k]);
            end
        end
    endtask

    // Dung chung cho L00-020/021/022: dat (va,vb) len tung cong, cac cong khac (0,0).
    task xz_case;
        input [8*8:1] id;
        input va, vb;
        integer gg;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                a = 4'b0000; b = 4'b0000;
                a[gg] = va; b[gg] = vb;
                #STEP;
                check_vec(id);
            end
        end
    endtask

    // L00-030: zero-delay. Sau 1 ps dau ra da phai cap nhat, theo ca hai chieu.
    task t_zero_delay;
        begin
            a = 4'b1111; b = 4'b1111; #STEP;     // y = 0
            a = 4'b0000;               #0.001;   // doi dau vao, doi 1 ps
            check_vec("L00-030");
            a = 4'b1111;               #0.001;
            check_vec("L00-030");
        end
    endtask

    // L00-040: tPLH. Voi tung cong: y chuyen 0 -> 1 dung sau TPLH (khong som hon).
    // Vong lap 4 cong cung la L00-045 (cung do tre cho ca bon cong).
    task t_tplh;
        integer gg;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                ta = 4'b0000; tb = 4'b0000;
                ta[gg] = 1'b1; tb[gg] = 1'b1;           // y[gg] = 0
                #(SETTLE);
                check_bit("L00-040", gg+1, 1'b0, ty[gg]);
                ta[gg] = 1'b0;                          // y[gg] bat dau len 1
                #(TPLH - EPS);
                check_bit("L00-040", gg+1, 1'b0, ty[gg]);   // chua doi
                #(2*EPS);
                check_bit("L00-040", gg+1, 1'b1, ty[gg]);   // da doi
            end
        end
    endtask

    // L00-041: tPHL. y chuyen 1 -> 0 dung sau TPHL.
    task t_tphl;
        integer gg;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                ta = 4'b0000; tb = 4'b0000;
                ta[gg] = 1'b0; tb[gg] = 1'b1;           // y[gg] = 1
                #(SETTLE);
                check_bit("L00-041", gg+1, 1'b1, ty[gg]);
                ta[gg] = 1'b1;                          // y[gg] bat dau xuong 0
                #(TPHL - EPS);
                check_bit("L00-041", gg+1, 1'b1, ty[gg]);   // chua doi
                #(2*EPS);
                check_bit("L00-041", gg+1, 1'b0, ty[gg]);   // da doi
            end
        end
    endtask

    // L00-043: xung dau vao hep hon do tre bi loc (do tre quan tinh), dau ra khong doi.
    task t_narrow_pulse;
        integer gg;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                ta = 4'b0000; tb = 4'b0000;
                ta[gg] = 1'b1; tb[gg] = 1'b1;           // y[gg] = 0
                #(SETTLE);
                ta[gg] = 1'b0;                          // xung thap, rong TPLH/2
                #(TPLH / 2.0);
                ta[gg] = 1'b1;
                #(2 * (TPLH + TPHL));
                check_bit("L00-043", gg+1, 1'b0, ty[gg]);
            end
        end
    endtask

    // L00-050: NAND lam cong dao (hai dau vao noi chung).
    task t_inverter;
        begin
            inv_in = 1'b0; #STEP; check_bit("L00-050", 1, 1'b1, inv_y);
            inv_in = 1'b1; #STEP; check_bit("L00-050", 1, 1'b0, inv_y);
            inv_in = 1'bx; #STEP; check_bit("L00-050", 1, 1'bx, inv_y);
        end
    endtask

    // ---- 8. Chuoi chay chinh ---------------------------------------------------------
    initial begin
        checks = 0; errors = 0;
        #STEP;                                  // a, b chua gan: dau vao toan x

        begin_test("L00-023"); check_vec("L00-023");   end_test("L00-023");   // khoi dong toan x
        begin_test("L00-010"); t_truth_table;          end_test("L00-010");
        begin_test("L00-011"); t_exhaustive;           end_test("L00-011");
        begin_test("L00-012"); t_independence;         end_test("L00-012");

        begin_test("L00-020");                                                 // x, gia tri kiem soat
            xz_case("L00-020", 1'b0, 1'bx);
            xz_case("L00-020", 1'bx, 1'b0);
        end_test("L00-020");
        begin_test("L00-021");                                                 // x, khong kiem soat
            xz_case("L00-021", 1'b1, 1'bx);
            xz_case("L00-021", 1'bx, 1'b1);
            xz_case("L00-021", 1'bx, 1'bx);
        end_test("L00-021");
        begin_test("L00-022");                                                 // dau vao nhay (z)
            xz_case("L00-022", 1'b0, 1'bz);
            xz_case("L00-022", 1'bz, 1'b0);
            xz_case("L00-022", 1'b1, 1'bz);
            xz_case("L00-022", 1'bz, 1'b1);
            xz_case("L00-022", 1'bz, 1'bz);
        end_test("L00-022");

        begin_test("L00-030"); t_zero_delay;           end_test("L00-030");
        begin_test("L00-040"); t_tplh;                 end_test("L00-040");
        begin_test("L00-041"); t_tphl;                 end_test("L00-041");
        begin_test("L00-043"); t_narrow_pulse;         end_test("L00-043");
        begin_test("L00-050"); t_inverter;             end_test("L00-050");

        $display("----------------------------------------------------------------");
        if (errors == 0)
            $display("TB_SN74LS00: PASS (%0d checks, 0 errors)", checks);
        else
            $display("TB_SN74LS00: FAIL (%0d checks, %0d errors)", checks, errors);
        $finish;
    end

    // Watchdog: neu testbench treo, in TIMEOUT va dung (khong co dong PASS = that bai).
    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS00: TIMEOUT");
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls00.vcd");
        $dumpvars(0, tb_sn74ls00);
    end
`endif

endmodule

`default_nettype wire
