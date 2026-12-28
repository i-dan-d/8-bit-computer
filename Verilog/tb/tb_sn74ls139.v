// Self-checking testbench for sn74ls139; implements test-plan IDs L139-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls139 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls139 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls139_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls139;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam TPLH_SEL2 = MAX_TIMING ? 20 : 13;
    localparam TPHL_SEL2 = MAX_TIMING ? 33 : 22;
    localparam TPLH_SEL3 = MAX_TIMING ? 29 : 18;
    localparam TPHL_SEL3 = MAX_TIMING ? 38 : 25;
    localparam TPLH_EN2 = MAX_TIMING ? 24 : 16;
    localparam TPHL_EN2 = MAX_TIMING ? 32 : 21;
    localparam SETTLE = 38 + 20;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg a1, b1, a2, b2;
    reg e_n1, e_n2;
    wire [7:0] y;

    reg ta1, tb1, ta2, tb2;
    reg te_n1, te_n2;
    wire [7:0] ty;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls139 dut (
        .a1(a1), .a2(a2), .b1(b1), .b2(b2),
        .e_n1(e_n1), .e_n2(e_n2),
        .o1_1(y[0]), .o1_2(y[1]), .o1_3(y[2]), .o1_4(y[3]),
        .o2_1(y[4]), .o2_2(y[5]), .o2_3(y[6]), .o2_4(y[7])
    );

    sn74ls139 #(
        .T_PLH_SEL2(TPLH_SEL2), .T_PHL_SEL2(TPHL_SEL2),
        .T_PLH_SEL3(TPLH_SEL3), .T_PHL_SEL3(TPHL_SEL3),
        .T_PLH_EN2(TPLH_EN2), .T_PHL_EN2(TPHL_EN2)
    ) dut_timing (
        .a1(ta1), .a2(ta2), .b1(tb1), .b2(tb2),
        .e_n1(te_n1), .e_n2(te_n2),
        .o1_1(ty[0]), .o1_2(ty[1]), .o1_3(ty[2]), .o1_4(ty[3]),
        .o2_1(ty[4]), .o2_2(ty[5]), .o2_3(ty[6]), .o2_4(ty[7])
    );

    function [3:0] expected_decode;
        input enable_n, address_b, address_a;
        begin
            if (enable_n === 1'b1)
                expected_decode = 4'b1111;
            else begin
                case ({address_b, address_a})
                    2'b00: expected_decode = 4'b1110;
                    2'b01: expected_decode = 4'b1101;
                    2'b10: expected_decode = 4'b1011;
                    2'b11: expected_decode = 4'b0111;
                    default: expected_decode = 4'bxxxx;
                endcase
            end
        end
    endfunction

    function [7:0] expected_outputs;
        input enable1, enable2;
        input address_b1, address_a1, address_b2, address_a2;
        begin
            expected_outputs = {
                expected_decode(enable2, address_b2, address_a2),
                expected_decode(enable1, address_b1, address_a1)
            };
        end
    endfunction

    task check_bus;
        input [8*8-1:0] id;
        input [7:0] expected;
        input [7:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected={o2_4..o2_1,o1_4..o1_1}=%b actual=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected={o2_4..o2_1,o1_4..o1_1}=%b actual=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: outputs=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: outputs=%b @%0t", id, actual, $time);
            end
        end
    endtask

    task check_bit;
        input [8*8-1:0] id;
        input integer output_index;
        input expected, actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s output[%0d]: expected=%b actual=%b @%0t",
                         id, output_index, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s output[%0d]: expected=%b actual=%b @%0t",
                          id, output_index, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s output[%0d]: y=%b @%0t",
                         id, output_index, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s output[%0d]: y=%b @%0t",
                          id, output_index, actual, $time);
            end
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
        integer half, address;
        reg [3:0] active_outputs;
        begin
            for (half = 0; half < 2; half = half + 1) begin
                for (address = 0; address < 4; address = address + 1) begin
                    a1 = 1'b0;
                    b1 = 1'b0;
                    a2 = 1'b0;
                    b2 = 1'b0;
                    if (half == 0) begin
                        e_n1 = 1'b0;
                        e_n2 = 1'b1;
                        {b1, a1} = address[1:0];
                    end else begin
                        e_n1 = 1'b1;
                        e_n2 = 1'b0;
                        {b2, a2} = address[1:0];
                    end
                    active_outputs = expected_decode(1'b0, address[1], address[0]);
                    #STEP;
                    if (half == 0)
                        check_bus("L139-010", {4'b1111, active_outputs}, y);
                    else
                        check_bus("L139-010", {active_outputs, 4'b1111}, y);
                end
            end
        end
    endtask

    task t_disable;
        integer half, address;
        begin
            for (half = 0; half < 2; half = half + 1) begin
                e_n1 = 1'b1;
                e_n2 = 1'b1;
                for (address = 0; address < 4; address = address + 1) begin
                    if (half == 0)
                        {b1, a1} = address[1:0];
                    else
                        {b2, a2} = address[1:0];
                    #STEP;
                    check_bus("L139-011", 8'b1111_1111, y);
                end
            end
        end
    endtask

    task t_exhaustive;
        integer vector, output_index, vectors_passed, errors_before;
        reg [7:0] expected_vector;
        begin
            vectors_passed = 0;
            for (vector = 0; vector < 64; vector = vector + 1) begin
                {e_n2, b2, a2, e_n1, b1, a1} = vector[5:0];
                #STEP;
                errors_before = errors;
                expected_vector = expected_outputs(e_n1, e_n2, b1, a1, b2, a2);
                for (output_index = 0; output_index < 8; output_index = output_index + 1)
                    check_bit("L139-012", output_index,
                              expected_vector[output_index], y[output_index]);
                if (errors == errors_before)
                    vectors_passed = vectors_passed + 1;
            end
            $display("L139-012 vectors: %0d/64", vectors_passed);
            $fdisplay(logfd, "L139-012 vectors: %0d/64", vectors_passed);
        end
    endtask

    task xz_disabled_case;
        input integer half;
        input integer address_bit;
        input value;
        begin
            a1 = 1'b0;
            b1 = 1'b0;
            a2 = 1'b0;
            b2 = 1'b0;
            e_n1 = 1'b1;
            e_n2 = 1'b1;
            if (half == 0) begin
                if (address_bit == 0)
                    a1 = value;
                else
                    b1 = value;
            end else begin
                if (address_bit == 0)
                    a2 = value;
                else
                    b2 = value;
            end
            #STEP;
            check_bus("L139-020", 8'b1111_1111, y);
        end
    endtask

    task xz_enabled_case;
        input integer half;
        input integer address_bit;
        input value;
        integer other_address, output_base;
        begin
            a1 = 1'b0;
            b1 = 1'b0;
            a2 = 1'b0;
            b2 = 1'b0;
            e_n1 = (half == 0) ? 1'b0 : 1'b1;
            e_n2 = (half == 1) ? 1'b0 : 1'b1;
            if (half == 0) begin
                if (address_bit == 0)
                    a1 = value;
                else
                    b1 = value;
                output_base = 0;
            end else begin
                if (address_bit == 0)
                    a2 = value;
                else
                    b2 = value;
                output_base = 4;
            end
            other_address = (address_bit == 0) ? 1 : 2;
            #STEP;
            check_bit("L139-020", output_base, 1'bx, y[output_base]);
            check_bit("L139-020", output_base + other_address,
                      1'bx, y[output_base + other_address]);
        end
    endtask

    task t_xz;
        integer half, address_bit;
        begin
            for (half = 0; half < 2; half = half + 1) begin
                for (address_bit = 0; address_bit < 2; address_bit = address_bit + 1) begin
                    xz_disabled_case(half, address_bit, 1'bx);
                    xz_disabled_case(half, address_bit, 1'bz);
                    xz_enabled_case(half, address_bit, 1'bx);
                    xz_enabled_case(half, address_bit, 1'bz);
                end
            end
        end
    endtask

    task t_zero_delay;
        begin
            a1 = 1'b0;
            b1 = 1'b0;
            a2 = 1'b0;
            b2 = 1'b0;
            e_n1 = 1'b1;
            e_n2 = 1'b1;
            #STEP;
            check_bus("L139-030", 8'b1111_1111, y);
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            #0.001;
            check_bus("L139-030", 8'b1110_1110, y);
            a1 = 1'b1;
            b1 = 1'b1;
            a2 = 1'b1;
            b2 = 1'b1;
            #0.001;
            check_bus("L139-030", 8'b0111_0111, y);
            e_n1 = 1'b1;
            e_n2 = 1'b1;
            #0.001;
            check_bus("L139-030", 8'b1111_1111, y);
        end
    endtask

    task check_timing_bit;
        input [8*8-1:0] id;
        input integer output_index;
        input integer delay_ns;
        input expected_before, expected_after;
        begin
            check_bit(id, output_index, expected_before, ty[output_index]);
            #(delay_ns - EPS);
            check_bit(id, output_index, expected_before, ty[output_index]);
            #(2 * EPS);
            check_bit(id, output_index, expected_after, ty[output_index]);
        end
    endtask

    task t_select_2level;
        begin
            ta1 = 1'b0;
            tb1 = 1'b0;
            ta2 = 1'b0;
            tb2 = 1'b0;
            te_n1 = 1'b0;
            te_n2 = 1'b1;
            #(SETTLE);
            ta1 = 1'b1;
            check_timing_bit("L139-040", 0, TPLH_SEL2, 1'b0, 1'b1);
            #(SETTLE);
            ta1 = 1'b0;
            check_timing_bit("L139-040", 0, TPHL_SEL2, 1'b1, 1'b0);
        end
    endtask

    task t_select_3level;
        begin
            ta1 = 1'b0;
            tb1 = 1'b0;
            ta2 = 1'b0;
            tb2 = 1'b0;
            te_n1 = 1'b0;
            te_n2 = 1'b1;
            #(SETTLE);
            tb1 = 1'b1;
            check_timing_bit("L139-040", 0, TPLH_SEL3, 1'b0, 1'b1);
            #(SETTLE);
            tb1 = 1'b0;
            check_timing_bit("L139-040", 0, TPHL_SEL3, 1'b1, 1'b0);
        end
    endtask

    task t_enable_timing;
        begin
            ta1 = 1'b0;
            tb1 = 1'b0;
            ta2 = 1'b0;
            tb2 = 1'b0;
            te_n1 = 1'b0;
            te_n2 = 1'b1;
            #(SETTLE);
            te_n1 = 1'b1;
            check_timing_bit("L139-041", 0, TPLH_EN2, 1'b0, 1'b1);
            #(SETTLE);
            te_n1 = 1'b0;
            check_timing_bit("L139-041", 0, TPHL_EN2, 1'b1, 1'b0);
        end
    endtask

    task t_independent_halves;
        begin
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            a1 = 1'b1;
            b1 = 1'b0;
            a2 = 1'b0;
            b2 = 1'b1;
            #STEP;
            check_bus("L139-050", 8'b1011_1101, y);
            $display("L139-050 first: o1=%b o2=%b", y[3:0], y[7:4]);
            $fdisplay(logfd, "L139-050 first: o1=%b o2=%b", y[3:0], y[7:4]);

            a1 = 1'b0;
            b1 = 1'b1;
            a2 = 1'b1;
            b2 = 1'b0;
            #STEP;
            check_bus("L139-050", 8'b1101_1011, y);
            $display("L139-050 swapped: o1=%b o2=%b", y[3:0], y[7:4]);
            $fdisplay(logfd, "L139-050 swapped: o1=%b o2=%b", y[3:0], y[7:4]);
        end
    endtask

    initial begin
        checks = 0;
        errors = 0;
        logfd = 0;

        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls139_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls139_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open SN74LS139 testbench log.");
            $finish;
        end

        $display("SN74LS139 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd, "SN74LS139 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd,
                  "SEL2: %0d/%0d ns; SEL3: %0d/%0d ns; EN2: %0d/%0d ns (tPLH/tPHL)",
                  TPLH_SEL2, TPHL_SEL2, TPLH_SEL3, TPHL_SEL3, TPLH_EN2, TPHL_EN2);

        a1 = 1'bx;
        b1 = 1'bx;
        a2 = 1'bx;
        b2 = 1'bx;
        e_n1 = 1'bx;
        e_n2 = 1'bx;
        ta1 = 1'bx;
        tb1 = 1'bx;
        ta2 = 1'bx;
        tb2 = 1'bx;
        te_n1 = 1'bx;
        te_n2 = 1'bx;
        #STEP;

        begin_test("L139-010"); t_truth_table; end_test("L139-010");
        begin_test("L139-011"); t_disable; end_test("L139-011");
        begin_test("L139-012"); t_exhaustive; end_test("L139-012");
        begin_test("L139-020"); t_xz; end_test("L139-020");
        begin_test("L139-030"); t_zero_delay; end_test("L139-030");
        begin_test("L139-040");
            t_select_2level;
            t_select_3level;
        end_test("L139-040");
        begin_test("L139-041"); t_enable_timing; end_test("L139-041");
        begin_test("L139-050"); t_independent_halves; end_test("L139-050");

        $display("------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS139: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS139: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS139: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS139: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS139: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS139: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls139.vcd");
        $dumpvars(0, tb_sn74ls139);
    end
`endif

endmodule

`default_nettype wire
