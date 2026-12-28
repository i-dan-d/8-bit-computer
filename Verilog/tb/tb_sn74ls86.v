// Self-checking testbench for sn74ls86; implements test-plan IDs L86-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls86 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls86 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls86_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls86;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam TPLH_LOW = MAX_TIMING ? 23 : 12;
    localparam TPHL_LOW = MAX_TIMING ? 17 : 10;
    localparam TPLH_HIGH = MAX_TIMING ? 30 : 20;
    localparam TPHL_HIGH = MAX_TIMING ? 22 : 13;
    localparam SETTLE = 20 + TPLH_HIGH + TPHL_HIGH;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg [3:0] a, b;
    wire [3:0] y;

    reg [3:0] ta_low, tb_low;
    wire [3:0] ty_low;

    reg [3:0] ta_high, tb_high;
    wire [3:0] ty_high;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls86 dut (
        .a1(a[0]), .b1(b[0]), .y1(y[0]),
        .a2(a[1]), .b2(b[1]), .y2(y[1]),
        .a3(a[2]), .b3(b[2]), .y3(y[2]),
        .a4(a[3]), .b4(b[3]), .y4(y[3])
    );

    sn74ls86 #(.T_PLH(TPLH_LOW), .T_PHL(TPHL_LOW)) dut_timing_low (
        .a1(ta_low[0]), .b1(tb_low[0]), .y1(ty_low[0]),
        .a2(ta_low[1]), .b2(tb_low[1]), .y2(ty_low[1]),
        .a3(ta_low[2]), .b3(tb_low[2]), .y3(ty_low[2]),
        .a4(ta_low[3]), .b4(tb_low[3]), .y4(ty_low[3])
    );

    sn74ls86 #(.T_PLH(TPLH_HIGH), .T_PHL(TPHL_HIGH)) dut_timing_high (
        .a1(ta_high[0]), .b1(tb_high[0]), .y1(ty_high[0]),
        .a2(ta_high[1]), .b2(tb_high[1]), .y2(ty_high[1]),
        .a3(ta_high[2]), .b3(tb_high[2]), .y3(ty_high[2]),
        .a4(ta_high[3]), .b4(tb_high[3]), .y4(ty_high[3])
    );

    function expected_xor;
        input va, vb;
        begin
            case ({va, vb})
                2'b00: expected_xor = 1'b0;
                2'b01: expected_xor = 1'b1;
                2'b10: expected_xor = 1'b1;
                2'b11: expected_xor = 1'b0;
                default: expected_xor = 1'bx;
            endcase
        end
    endfunction

    task check_bit;
        input [8*8-1:0] id;
        input integer gate;
        input expected;
        input actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s gate %0d: expected=%b actual=%b @%0t",
                         id, gate, expected, actual, $time);
                $fdisplay(logfd, "[FAIL] %0s gate %0d: expected=%b actual=%b @%0t",
                          id, gate, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s gate %0d: y=%b @%0t", id, gate, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s gate %0d: y=%b @%0t", id, gate, actual, $time);
            end
        end
    endtask

    task check_vec;
        input [8*8-1:0] id;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1)
                check_bit(id, gate + 1, expected_xor(a[gate], b[gate]), y[gate]);
        end
    endtask

    task begin_test;
        input [8*8-1:0] id;
        begin
            checks_start = checks;
            errors_start = errors;
        end
    endtask

    task end_test;
        input [8*8-1:0] id;
        begin
            $display("[%0s] %0s: %0d checks, %0d errors",
                     (errors == errors_start) ? "PASS" : "FAIL",
                     id, checks - checks_start, errors - errors_start);
            $fdisplay(logfd, "[%0s] %0s: %0d checks, %0d errors",
                      (errors == errors_start) ? "PASS" : "FAIL",
                      id, checks - checks_start, errors - errors_start);
        end
    endtask

    task t_truth_table;
        reg [3:0] truth;
        integer gate, vector;
        begin
            truth = 4'b0110;
            for (gate = 0; gate < 4; gate = gate + 1) begin
                for (vector = 0; vector < 4; vector = vector + 1) begin
                    a = 4'b0000;
                    b = 4'b0000;
                    a[gate] = vector[1];
                    b[gate] = vector[0];
                    #STEP;
                    check_bit("L86-010", gate + 1, truth[vector], y[gate]);
                end
            end
        end
    endtask

    task t_exhaustive;
        integer vector, vectors_passed, errors_before;
        begin
            vectors_passed = 0;
            for (vector = 0; vector < 256; vector = vector + 1) begin
                {b, a} = vector[7:0];
                #STEP;
                errors_before = errors;
                check_vec("L86-011");
                if (errors == errors_before)
                    vectors_passed = vectors_passed + 1;
            end
            $display("L86-011 vectors: %0d/256", vectors_passed);
            $fdisplay(logfd, "L86-011 vectors: %0d/256", vectors_passed);
        end
    endtask

    task xz_case;
        input va, vb;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                a = 4'b0000;
                b = 4'b0000;
                a[gate] = va;
                b[gate] = vb;
                #STEP;
                check_bit("L86-020", gate + 1, 1'bx, y[gate]);
            end
        end
    endtask

    task t_zero_delay;
        begin
            a = 4'b0000;
            b = 4'b0000;
            #STEP;
            a = 4'b1111;
            #0.001;
            check_vec("L86-030");
            a = 4'b0000;
            #0.001;
            check_vec("L86-030");
        end
    endtask

    task t_tplh_low;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_low = 4'b0000;
                tb_low = 4'b0000;
                #(SETTLE);
                ta_low[gate] = 1'b1;
                check_bit("L86-040", gate + 1, 1'b0, ty_low[gate]);
                #(TPLH_LOW - EPS);
                check_bit("L86-040", gate + 1, 1'b0, ty_low[gate]);
                #(2 * EPS);
                check_bit("L86-040", gate + 1, 1'b1, ty_low[gate]);
            end
        end
    endtask

    task t_tphl_low;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_low = 4'b1111;
                tb_low = 4'b0000;
                #(SETTLE);
                ta_low[gate] = 1'b0;
                check_bit("L86-041", gate + 1, 1'b1, ty_low[gate]);
                #(TPHL_LOW - EPS);
                check_bit("L86-041", gate + 1, 1'b1, ty_low[gate]);
                #(2 * EPS);
                check_bit("L86-041", gate + 1, 1'b0, ty_low[gate]);
            end
        end
    endtask

    task t_tplh_high;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_high = 4'b1111;
                tb_high = 4'b1111;
                #(SETTLE);
                ta_high[gate] = 1'b0;
                check_bit("L86-042", gate + 1, 1'b0, ty_high[gate]);
                #(TPLH_HIGH - EPS);
                check_bit("L86-042", gate + 1, 1'b0, ty_high[gate]);
                #(2 * EPS);
                check_bit("L86-042", gate + 1, 1'b1, ty_high[gate]);
            end
        end
    endtask

    task t_tphl_high;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_high = 4'b0000;
                tb_high = 4'b1111;
                #(SETTLE);
                ta_high[gate] = 1'b1;
                check_bit("L86-043", gate + 1, 1'b1, ty_high[gate]);
                #(TPHL_HIGH - EPS);
                check_bit("L86-043", gate + 1, 1'b1, ty_high[gate]);
                #(2 * EPS);
                check_bit("L86-043", gate + 1, 1'b0, ty_high[gate]);
            end
        end
    endtask

    task t_narrow_pulse;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_low = 4'b0000;
                tb_low = 4'b0000;
                #(SETTLE);
                ta_low[gate] = 1'b1;
                #5;
                ta_low[gate] = 1'b0;
                #(SETTLE);
                check_bit("L86-044", gate + 1, 1'b0, ty_low[gate]);
            end

            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta_low = 4'b1111;
                tb_low = 4'b0000;
                #(SETTLE);
                ta_low[gate] = 1'b0;
                #5;
                ta_low[gate] = 1'b1;
                #(SETTLE);
                check_bit("L86-044", gate + 1, 1'b1, ty_low[gate]);
            end
        end
    endtask

    task t_alu_use;
        begin
            a = 4'b1010;
            b = 4'b1111;
            #STEP;
            check_vec("L86-050");
            b = 4'b0000;
            #STEP;
            check_vec("L86-050");
        end
    endtask

    initial begin
        checks = 0;
        errors = 0;
        logfd = 0;

        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls86_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls86_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open SN74LS86 testbench log.");
            $finish;
        end

        $display("SN74LS86 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd, "SN74LS86 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd, "LOW: tPLH=%0d ns, tPHL=%0d ns; HIGH: tPLH=%0d ns, tPHL=%0d ns",
                  TPLH_LOW, TPHL_LOW, TPLH_HIGH, TPHL_HIGH);

        a = 4'bxxxx;
        b = 4'bxxxx;
        ta_low = 4'bxxxx;
        tb_low = 4'bxxxx;
        ta_high = 4'bxxxx;
        tb_high = 4'bxxxx;
        #STEP;

        begin_test("L86-010"); t_truth_table; end_test("L86-010");
        begin_test("L86-011"); t_exhaustive; end_test("L86-011");
        begin_test("L86-020");
            xz_case(1'b0, 1'bx);
            xz_case(1'bx, 1'b0);
            xz_case(1'b1, 1'bx);
            xz_case(1'bx, 1'b1);
            xz_case(1'bx, 1'bx);
            xz_case(1'b0, 1'bz);
            xz_case(1'bz, 1'b0);
            xz_case(1'b1, 1'bz);
            xz_case(1'bz, 1'b1);
            xz_case(1'bz, 1'bz);
        end_test("L86-020");
        begin_test("L86-030"); t_zero_delay; end_test("L86-030");
        begin_test("L86-040"); t_tplh_low; end_test("L86-040");
        begin_test("L86-041"); t_tphl_low; end_test("L86-041");
        begin_test("L86-042"); t_tplh_high; end_test("L86-042");
        begin_test("L86-043"); t_tphl_high; end_test("L86-043");
        begin_test("L86-044"); t_narrow_pulse; end_test("L86-044");
        begin_test("L86-050"); t_alu_use; end_test("L86-050");

        $display("------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS86: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS86: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS86: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS86: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS86: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS86: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls86.vcd");
        $dumpvars(0, tb_sn74ls86);
    end
`endif

endmodule

`default_nettype wire
