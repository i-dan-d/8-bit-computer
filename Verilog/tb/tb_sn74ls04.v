// Self-checking testbench for sn74ls04; implements test-plan IDs L04-xxx.
//
// ModelSim (from the Verilog project directory):
//   vlog libmodules/sn74ls04.v tb/tb_sn74ls04.v
//   vsim -c work.tb_sn74ls04 -do "run -all; quit -f"
//   vsim -c work.tb_sn74ls04 -GTPLH=15 -GTPHL=15 -do "run -all; quit -f"
// Each run writes its transcript to sim\logs\ (typical/max selected by parameters).
// Expected result: TB_SN74LS04: PASS (546 checks, 0 errors).

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls04;

    parameter TPLH = 9;
    parameter TPHL = 10;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam STEP = 1;
    localparam real EPS = 0.1;
    localparam SETTLE = TPLH + TPHL + 20;

    reg  [5:0] a;
    wire [5:0] y;

    reg  [5:0] ta;
    wire [5:0] ty;

    integer checks, errors;
    integer c0, e0;
    integer logfd;

    sn74ls04 dut (
        .a1(a[0]), .a2(a[1]), .a3(a[2]),
        .a4(a[3]), .a5(a[4]), .a6(a[5]),
        .y1(y[0]), .y2(y[1]), .y3(y[2]),
        .y4(y[3]), .y5(y[4]), .y6(y[5])
    );

    sn74ls04 #(.T_PLH(TPLH), .T_PHL(TPHL)) dut_timing (
        .a1(ta[0]), .a2(ta[1]), .a3(ta[2]),
        .a4(ta[3]), .a5(ta[4]), .a6(ta[5]),
        .y1(ty[0]), .y2(ty[1]), .y3(ty[2]),
        .y4(ty[3]), .y5(ty[4]), .y6(ty[5])
    );

    function expected_not;
        input value;
        begin
            case (value)
                1'b0:    expected_not = 1'b1;
                1'b1:    expected_not = 1'b0;
                default: expected_not = 1'bx;
            endcase
        end
    endfunction

    task check_bit;
        input [8*8:1] id;
        input integer gate;
        input expected;
        input actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s gate %0d: exp=%b got=%b @%0t ps",
                         id, gate, expected, actual, $time);
                $fdisplay(logfd, "[FAIL] %0s gate %0d: exp=%b got=%b @%0t ps",
                          id, gate, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s gate %0d: %b", id, gate, actual);
                $fdisplay(logfd, "[ ok ] %0s gate %0d: %b", id, gate, actual);
            end
        end
    endtask

    task check_vec;
        input [8*8:1] id;
        integer k;
        begin
            for (k = 0; k < 6; k = k + 1)
                check_bit(id, k + 1, expected_not(a[k]), y[k]);
        end
    endtask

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
                     (errors == e0) ? "PASS" : "FAIL",
                     id, checks - c0, errors - e0);
            $fdisplay(logfd, "[%0s] %0s: %0d checks, %0d errors",
                      (errors == e0) ? "PASS" : "FAIL",
                      id, checks - c0, errors - e0);
        end
    endtask

    task t_truth_table;
        reg [1:0] truth;
        integer k, gate;
        begin
            truth = 2'b01;
            for (gate = 0; gate < 6; gate = gate + 1) begin
                for (k = 0; k < 2; k = k + 1) begin
                    a = 6'b000000;
                    a[gate] = k[0];
                    #STEP;
                    check_bit("L04-010", gate + 1, truth[k[0]], y[gate]);
                end
            end
        end
    endtask

    task t_exhaustive;
        integer n, vectors, errors_before;
        begin
            vectors = 0;
            for (n = 0; n < 64; n = n + 1) begin
                a = n[5:0];
                #STEP;
                errors_before = errors;
                check_vec("L04-011");
                if (errors == errors_before)
                    vectors = vectors + 1;
            end
            $display("L04-011 vectors: %0d/64", vectors);
            $fdisplay(logfd, "L04-011 vectors: %0d/64", vectors);
        end
    endtask

    task t_xz;
        input [8*8:1] id;
        input value;
        integer gate;
        begin
            for (gate = 0; gate < 6; gate = gate + 1) begin
                a = 6'b000000;
                a[gate] = value;
                #STEP;
                check_vec(id);
            end
        end
    endtask

    task t_zero_delay;
        begin
            a = 6'b000000;
            #STEP;
            a = 6'b111111;
            #0.001;
            check_vec("L04-030");
            a = 6'b000000;
            #0.001;
            check_vec("L04-030");
        end
    endtask

    task t_tplh;
        integer gate;
        begin
            for (gate = 0; gate < 6; gate = gate + 1) begin
                ta = 6'b000000;
                #(SETTLE);
                ta[gate] = 1'b1;
                #(SETTLE);
                check_bit("L04-040", gate + 1, 1'b0, ty[gate]);
                ta[gate] = 1'b0;
                #(TPLH - EPS);
                check_bit("L04-040", gate + 1, 1'b0, ty[gate]);
                #(2 * EPS);
                check_bit("L04-040", gate + 1, 1'b1, ty[gate]);
            end
        end
    endtask

    task t_tphl;
        integer gate;
        begin
            for (gate = 0; gate < 6; gate = gate + 1) begin
                ta = 6'b000000;
                #(SETTLE);
                ta[gate] = 1'b1;
                #(SETTLE);
                check_bit("L04-041", gate + 1, 1'b0, ty[gate]);
                ta[gate] = 1'b0;
                #(SETTLE);
                check_bit("L04-041", gate + 1, 1'b1, ty[gate]);
                ta[gate] = 1'b1;
                #(TPHL - EPS);
                check_bit("L04-041", gate + 1, 1'b1, ty[gate]);
                #(2 * EPS);
                check_bit("L04-041", gate + 1, 1'b0, ty[gate]);
            end
        end
    endtask

    task t_narrow_pulse;
        integer gate;
        begin
            for (gate = 0; gate < 6; gate = gate + 1) begin
                ta = 6'b000000;
                #(SETTLE);
                ta[gate] = 1'b1;
                #5;
                ta[gate] = 1'b0;
                #(SETTLE);
                check_bit("L04-042", gate + 1, 1'b1, ty[gate]);

                ta[gate] = 1'b1;
                #(SETTLE);
                ta[gate] = 1'b0;
                #5;
                ta[gate] = 1'b1;
                #(SETTLE);
                check_bit("L04-042", gate + 1, 1'b0, ty[gate]);
            end
        end
    endtask

    task t_alternating;
        begin
            a = 6'b101010;
            #STEP;
            check_vec("L04-050");
            a = 6'b010101;
            #STEP;
            check_vec("L04-050");
        end
    endtask

    initial begin
        if (TPLH == 9 && TPHL == 10)
            logfd = $fopen("sim\\logs\\tb_sn74ls04_typ.log", "w");
        else if (TPLH == 15 && TPHL == 15)
            logfd = $fopen("sim\\logs\\tb_sn74ls04_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls04_custom.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS04: TPLH=%0d ns, TPHL=%0d ns", TPLH, TPHL);

        checks = 0;
        errors = 0;
        a = 6'bxxxxxx;
        ta = 6'bxxxxxx;
        #STEP;

        begin_test("L04-010"); t_truth_table; end_test("L04-010");
        begin_test("L04-011"); t_exhaustive;  end_test("L04-011");
        begin_test("L04-020");
            t_xz("L04-020", 1'bx);
            t_xz("L04-020", 1'bz);
        end_test("L04-020");
        begin_test("L04-030"); t_zero_delay; end_test("L04-030");
        begin_test("L04-040"); t_tplh;       end_test("L04-040");
        begin_test("L04-041"); t_tphl;       end_test("L04-041");
        begin_test("L04-042"); t_narrow_pulse; end_test("L04-042");
        begin_test("L04-050"); t_alternating; end_test("L04-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS04: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS04: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS04: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS04: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS04: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS04: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls04.vcd");
        $dumpvars(0, tb_sn74ls04);
    end
`endif

endmodule

`default_nettype wire
