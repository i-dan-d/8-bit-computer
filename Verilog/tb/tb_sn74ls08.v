// Self-checking testbench for sn74ls08; implements test-plan IDs L08-xxx.
//
// ModelSim (from the Verilog project directory):
//   vlog libmodules/sn74ls08.v tb/tb_sn74ls08.v
//   vsim -c work.tb_sn74ls08 -do "run -all; quit -f"
//   vsim -c work.tb_sn74ls08 -GTPLH=27 -GTPHL=19 -do "run -all; quit -f"
// Each run writes its transcript to sim\logs\ (typical/max selected by parameters).
// Expected result: TB_SN74LS08: PASS (1248 checks, 0 errors).

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls08;

    parameter real TPLH = 17.5;
    parameter real TPHL = 12.0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam STEP = 1;
    localparam real EPS = 0.1;
    localparam real SETTLE = TPLH + TPHL + 20;

    reg  [3:0] a, b;
    wire [3:0] y;

    reg  [3:0] ta, tb;
    wire [3:0] ty;

    integer checks, errors;
    integer c0, e0;
    integer logfd;

    sn74ls08 dut (
        .a1(a[0]), .b1(b[0]), .y1(y[0]),
        .a2(a[1]), .b2(b[1]), .y2(y[1]),
        .a3(a[2]), .b3(b[2]), .y3(y[2]),
        .a4(a[3]), .b4(b[3]), .y4(y[3])
    );

    sn74ls08 #(.T_PLH(TPLH), .T_PHL(TPHL)) dut_timing (
        .a1(ta[0]), .b1(tb[0]), .y1(ty[0]),
        .a2(ta[1]), .b2(tb[1]), .y2(ty[1]),
        .a3(ta[2]), .b3(tb[2]), .y3(ty[2]),
        .a4(ta[3]), .b4(tb[3]), .y4(ty[3])
    );

    function expected_and;
        input va, vb;
        begin
            if (va === 1'b0 || vb === 1'b0)
                expected_and = 1'b0;
            else if (va === 1'b1 && vb === 1'b1)
                expected_and = 1'b1;
            else
                expected_and = 1'bx;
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
                $display("[FAIL] %0s gate %0d: a=%b b=%b exp=%b got=%b @%0t ps",
                         id, gate, a[gate-1], b[gate-1], expected, actual, $time);
                $fdisplay(logfd, "[FAIL] %0s gate %0d: a=%b b=%b exp=%b got=%b @%0t ps",
                          id, gate, a[gate-1], b[gate-1], expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s gate %0d: a=%b b=%b y=%b",
                         id, gate, a[gate-1], b[gate-1], actual);
                $fdisplay(logfd, "[ ok ] %0s gate %0d: a=%b b=%b y=%b",
                          id, gate, a[gate-1], b[gate-1], actual);
            end
        end
    endtask

    task check_vec;
        input [8*8:1] id;
        integer k;
        begin
            for (k = 0; k < 4; k = k + 1)
                check_bit(id, k + 1, expected_and(a[k], b[k]), y[k]);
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
        reg [3:0] truth;
        integer k, gate;
        begin
            truth = 4'b1000;
            for (gate = 0; gate < 4; gate = gate + 1) begin
                for (k = 0; k < 4; k = k + 1) begin
                    a = 4'b0000;
                    b = 4'b0000;
                    a[gate] = k[1];
                    b[gate] = k[0];
                    #STEP;
                    check_bit("L08-010", gate + 1, truth[k], y[gate]);
                end
            end
        end
    endtask

    task t_exhaustive;
        integer n, vectors, errors_before;
        begin
            vectors = 0;
            for (n = 0; n < 256; n = n + 1) begin
                {b, a} = n[7:0];
                #STEP;
                errors_before = errors;
                check_vec("L08-011");
                if (errors == errors_before)
                    vectors = vectors + 1;
            end
            $display("L08-011 vectors: %0d/256", vectors);
            $fdisplay(logfd, "L08-011 vectors: %0d/256", vectors);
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
                check_vec("L08-020");
            end
        end
    endtask

    task t_zero_delay;
        begin
            a = 4'b1111;
            b = 4'b1111;
            #STEP;
            a = 4'b0000;
            #0.001;
            check_vec("L08-030");
            a = 4'b1111;
            #0.001;
            check_vec("L08-030");
        end
    endtask

    task t_tplh;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta = 4'b0000;
                tb = 4'b1111;
                #(SETTLE);
                check_bit("L08-040", gate + 1, 1'b0, ty[gate]);
                ta[gate] = 1'b1;
                #(TPLH - EPS);
                check_bit("L08-040", gate + 1, 1'b0, ty[gate]);
                #(2 * EPS);
                check_bit("L08-040", gate + 1, 1'b1, ty[gate]);
            end
        end
    endtask

    task t_tphl;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta = 4'b1111;
                tb = 4'b1111;
                #(SETTLE);
                check_bit("L08-041", gate + 1, 1'b1, ty[gate]);
                ta[gate] = 1'b0;
                #(TPHL - EPS);
                check_bit("L08-041", gate + 1, 1'b1, ty[gate]);
                #(2 * EPS);
                check_bit("L08-041", gate + 1, 1'b0, ty[gate]);
            end
        end
    endtask

    task t_narrow_pulse;
        integer gate;
        begin
            for (gate = 0; gate < 4; gate = gate + 1) begin
                ta = 4'b0000;
                tb = 4'b1111;
                #(SETTLE);
                ta[gate] = 1'b1;
                #5;
                ta[gate] = 1'b0;
                #(SETTLE);
                check_bit("L08-042", gate + 1, 1'b0, ty[gate]);

                ta[gate] = 1'b1;
                #(SETTLE);
                ta[gate] = 1'b0;
                #5;
                ta[gate] = 1'b1;
                #(SETTLE);
                check_bit("L08-042", gate + 1, 1'b1, ty[gate]);
            end
        end
    endtask

    task t_independence;
        begin
            a = 4'b1100;
            b = 4'b1010;
            #STEP;
            check_vec("L08-050");
            a = 4'b0110;
            b = 4'b1101;
            #STEP;
            check_vec("L08-050");
        end
    endtask

    initial begin
        if (TPLH == 17.5 && TPHL == 12.0)
            logfd = $fopen("sim\\logs\\tb_sn74ls08_typ.log", "w");
        else if (TPLH == 27.0 && TPHL == 19.0)
            logfd = $fopen("sim\\logs\\tb_sn74ls08_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls08_custom.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS08: TPLH=%0.1f ns, TPHL=%0.1f ns", TPLH, TPHL);

        checks = 0;
        errors = 0;
        a = 4'bxxxx;
        b = 4'bxxxx;
        ta = 4'bxxxx;
        tb = 4'bxxxx;
        #STEP;

        begin_test("L08-010"); t_truth_table; end_test("L08-010");
        begin_test("L08-011"); t_exhaustive;  end_test("L08-011");
        begin_test("L08-020");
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
        end_test("L08-020");
        begin_test("L08-030"); t_zero_delay;   end_test("L08-030");
        begin_test("L08-040"); t_tplh;         end_test("L08-040");
        begin_test("L08-041"); t_tphl;         end_test("L08-041");
        begin_test("L08-042"); t_narrow_pulse; end_test("L08-042");
        begin_test("L08-050"); t_independence; end_test("L08-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS08: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS08: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS08: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS08: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS08: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS08: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls08.vcd");
        $dumpvars(0, tb_sn74ls08);
    end
`endif

endmodule

`default_nettype wire
