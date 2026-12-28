// Self-checking testbench for sn74ls138; implements test-plan IDs L138-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls138 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls138 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls138_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls138;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam TPLH_SEL2 = MAX_TIMING ? 20 : 11;
    localparam TPHL_SEL2 = MAX_TIMING ? 41 : 18;
    localparam TPLH_SEL3 = MAX_TIMING ? 27 : 21;
    localparam TPHL_SEL3 = MAX_TIMING ? 39 : 20;
    localparam TPLH_EN2 = MAX_TIMING ? 18 : 12;
    localparam TPHL_EN2 = MAX_TIMING ? 32 : 20;
    localparam TPLH_EN3 = MAX_TIMING ? 26 : 14;
    localparam TPHL_EN3 = MAX_TIMING ? 38 : 13;
    localparam SETTLE = 41 + 20;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg [2:0] a;
    reg e3, e_n1, e_n2;
    wire [7:0] y;

    reg [2:0] ta;
    reg te3, te_n1, te_n2;
    wire [7:0] ty;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls138 dut (
        .a1(a[0]), .a2(a[1]), .a3(a[2]),
        .e3(e3), .e_n1(e_n1), .e_n2(e_n2),
        .o_n1(y[0]), .o_n2(y[1]), .o_n3(y[2]), .o_n4(y[3]),
        .o_n5(y[4]), .o_n6(y[5]), .o_n7(y[6]), .o_n8(y[7])
    );

    sn74ls138 #(
        .T_PLH_SEL2(TPLH_SEL2), .T_PHL_SEL2(TPHL_SEL2),
        .T_PLH_SEL3(TPLH_SEL3), .T_PHL_SEL3(TPHL_SEL3),
        .T_PLH_EN2(TPLH_EN2), .T_PHL_EN2(TPHL_EN2),
        .T_PLH_EN3(TPLH_EN3), .T_PHL_EN3(TPHL_EN3)
    ) dut_timing (
        .a1(ta[0]), .a2(ta[1]), .a3(ta[2]),
        .e3(te3), .e_n1(te_n1), .e_n2(te_n2),
        .o_n1(ty[0]), .o_n2(ty[1]), .o_n3(ty[2]), .o_n4(ty[3]),
        .o_n5(ty[4]), .o_n6(ty[5]), .o_n7(ty[6]), .o_n8(ty[7])
    );

    function [7:0] expected_decode;
        input [2:0] address;
        begin
            case (address)
                3'b000: expected_decode = 8'b1111_1110;
                3'b001: expected_decode = 8'b1111_1101;
                3'b010: expected_decode = 8'b1111_1011;
                3'b011: expected_decode = 8'b1111_0111;
                3'b100: expected_decode = 8'b1110_1111;
                3'b101: expected_decode = 8'b1101_1111;
                3'b110: expected_decode = 8'b1011_1111;
                3'b111: expected_decode = 8'b0111_1111;
                default: expected_decode = 8'bxxxxxxxx;
            endcase
        end
    endfunction

    function [7:0] expected_outputs;
        input enable_high, enable_low1, enable_low2;
        input [2:0] address;
        begin
            if (enable_high === 1'b1 &&
                enable_low1 === 1'b0 &&
                enable_low2 === 1'b0)
                expected_outputs = expected_decode(address);
            else
                expected_outputs = 8'b1111_1111;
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
                $display("[FAIL] %0s: a=%b enables=%b%b%b expected=%b actual=%b @%0t",
                         id, a, e3, e_n1, e_n2, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: a=%b enables=%b%b%b expected=%b actual=%b @%0t",
                          id, a, e3, e_n1, e_n2, expected, actual, $time);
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
                $display("[FAIL] %0s o_n%0d: expected=%b actual=%b @%0t",
                         id, output_index + 1, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s o_n%0d: expected=%b actual=%b @%0t",
                          id, output_index + 1, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s o_n%0d: y=%b @%0t",
                         id, output_index + 1, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s o_n%0d: y=%b @%0t",
                          id, output_index + 1, actual, $time);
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
        integer address;
        begin
            e3 = 1'b1;
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            for (address = 0; address < 8; address = address + 1) begin
                a = address[2:0];
                #STEP;
                check_bus("L138-010", expected_decode(a), y);
            end
        end
    endtask

    task t_disable;
        integer enable_vector, address_index;
        begin
            for (enable_vector = 0; enable_vector < 8; enable_vector = enable_vector + 1) begin
                if (enable_vector != 4) begin
                    {e3, e_n1, e_n2} = enable_vector[2:0];
                    for (address_index = 0; address_index < 2; address_index = address_index + 1) begin
                        if (address_index == 0)
                            a = 3'b000;
                        else
                            a = 3'b101;
                        #STEP;
                        check_bus("L138-011", 8'b1111_1111, y);
                    end
                end
            end
        end
    endtask

    task t_exhaustive;
        integer vector, vectors_passed, errors_before;
        reg [7:0] expected_vector;
        begin
            vectors_passed = 0;
            for (vector = 0; vector < 64; vector = vector + 1) begin
                {e3, e_n1, e_n2, a} = vector[5:0];
                #STEP;
                errors_before = errors;
                expected_vector = expected_outputs(e3, e_n1, e_n2, a);
                check_bit("L138-012", 0, expected_vector[0], y[0]);
                check_bit("L138-012", 1, expected_vector[1], y[1]);
                check_bit("L138-012", 2, expected_vector[2], y[2]);
                check_bit("L138-012", 3, expected_vector[3], y[3]);
                check_bit("L138-012", 4, expected_vector[4], y[4]);
                check_bit("L138-012", 5, expected_vector[5], y[5]);
                check_bit("L138-012", 6, expected_vector[6], y[6]);
                check_bit("L138-012", 7, expected_vector[7], y[7]);
                if (errors == errors_before)
                    vectors_passed = vectors_passed + 1;
            end
            $display("L138-012 vectors: %0d/64", vectors_passed);
            $fdisplay(logfd, "L138-012 vectors: %0d/64", vectors_passed);
        end
    endtask

    task xz_disabled_case;
        input integer input_index;
        input value;
        begin
            a = 3'b000;
            e3 = 1'b0;
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            case (input_index)
                0: a[0] = value;
                1: a[1] = value;
                2: a[2] = value;
                3: e_n1 = value;
                4: e_n2 = value;
            endcase
            #STEP;
            check_bus("L138-020", 8'b1111_1111, y);
        end
    endtask

    task xz_address_case;
        input integer address_bit;
        input value;
        integer other_address;
        begin
            e3 = 1'b1;
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            a = 3'b000;
            a[address_bit] = value;
            other_address = 1 << address_bit;
            #STEP;
            check_bit("L138-020", 0, 1'bx, y[0]);
            check_bit("L138-020", other_address, 1'bx, y[other_address]);
        end
    endtask

    task t_xz;
        integer input_index, address_bit;
        begin
            for (input_index = 0; input_index < 5; input_index = input_index + 1) begin
                xz_disabled_case(input_index, 1'bx);
                xz_disabled_case(input_index, 1'bz);
            end
            for (address_bit = 0; address_bit < 3; address_bit = address_bit + 1) begin
                xz_address_case(address_bit, 1'bx);
                xz_address_case(address_bit, 1'bz);
            end
        end
    endtask

    task t_zero_delay;
        begin
            e3 = 1'b1;
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            a = 3'b000;
            #STEP;
            check_bus("L138-030", expected_decode(3'b000), y);
            a = 3'b111;
            #0.001;
            check_bus("L138-030", expected_decode(3'b111), y);
            e3 = 1'b0;
            #0.001;
            check_bus("L138-030", 8'b1111_1111, y);
        end
    endtask

    task check_timing_output;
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
        integer selector;
        begin
            for (selector = 0; selector < 2; selector = selector + 1) begin
                ta = 3'b000;
                te3 = 1'b1;
                te_n1 = 1'b0;
                te_n2 = 1'b0;
                #(SETTLE);
                ta[selector] = 1'b1;
                check_timing_output("L138-040", 0, TPLH_SEL2, 1'b0, 1'b1);
                #(SETTLE);
                ta[selector] = 1'b0;
                check_timing_output("L138-040", 0, TPHL_SEL2, 1'b1, 1'b0);
            end
        end
    endtask

    task t_select_3level;
        begin
            ta = 3'b000;
            te3 = 1'b1;
            te_n1 = 1'b0;
            te_n2 = 1'b0;
            #(SETTLE);
            ta[2] = 1'b1;
            check_timing_output("L138-040", 0, TPLH_SEL3, 1'b0, 1'b1);
            #(SETTLE);
            ta[2] = 1'b0;
            check_timing_output("L138-040", 0, TPHL_SEL3, 1'b1, 1'b0);
        end
    endtask

    task t_enable_2level;
        begin
            ta = 3'b000;
            te3 = 1'b1;
            te_n1 = 1'b0;
            te_n2 = 1'b0;
            #(SETTLE);
            te3 = 1'b0;
            check_timing_output("L138-041", 0, TPLH_EN2, 1'b0, 1'b1);
            #(SETTLE);
            te3 = 1'b1;
            check_timing_output("L138-041", 0, TPHL_EN2, 1'b1, 1'b0);
        end
    endtask

    task t_enable_3level;
        integer enable_index;
        begin
            ta = 3'b000;
            te3 = 1'b1;
            te_n1 = 1'b0;
            te_n2 = 1'b0;
            for (enable_index = 0; enable_index < 2; enable_index = enable_index + 1) begin
                #(SETTLE);
                if (enable_index == 0)
                    te_n1 = 1'b1;
                else
                    te_n2 = 1'b1;
                check_timing_output("L138-041", 0, TPLH_EN3, 1'b0, 1'b1);
                #(SETTLE);
                if (enable_index == 0)
                    te_n1 = 1'b0;
                else
                    te_n2 = 1'b0;
                check_timing_output("L138-041", 0, TPHL_EN3, 1'b1, 1'b0);
            end
        end
    endtask

    task t_pin_order;
        integer address;
        begin
            e3 = 1'b1;
            e_n1 = 1'b0;
            e_n2 = 1'b0;
            for (address = 0; address < 8; address = address + 1) begin
                a = address[2:0];
                #STEP;
                check_bus("L138-050", expected_decode(a), y);
                $display("L138-050 addr=%03b o_n1=%b o_n2=%b o_n3=%b o_n4=%b o_n5=%b o_n6=%b o_n7=%b o_n8=%b",
                         a, y[0], y[1], y[2], y[3], y[4], y[5], y[6], y[7]);
                $fdisplay(logfd,
                          "L138-050 addr=%03b o_n1=%b o_n2=%b o_n3=%b o_n4=%b o_n5=%b o_n6=%b o_n7=%b o_n8=%b",
                          a, y[0], y[1], y[2], y[3], y[4], y[5], y[6], y[7]);
            end
        end
    endtask

    initial begin
        checks = 0;
        errors = 0;
        logfd = 0;

        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls138_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls138_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open SN74LS138 testbench log.");
            $finish;
        end

        $display("SN74LS138 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd, "SN74LS138 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd,
                  "SEL2: %0d/%0d ns; SEL3: %0d/%0d ns; EN2: %0d/%0d ns; EN3: %0d/%0d ns (tPLH/tPHL)",
                  TPLH_SEL2, TPHL_SEL2, TPLH_SEL3, TPHL_SEL3,
                  TPLH_EN2, TPHL_EN2, TPLH_EN3, TPHL_EN3);

        a = 3'bxxx;
        e3 = 1'bx;
        e_n1 = 1'bx;
        e_n2 = 1'bx;
        ta = 3'bxxx;
        te3 = 1'bx;
        te_n1 = 1'bx;
        te_n2 = 1'bx;
        #STEP;

        begin_test("L138-010"); t_truth_table; end_test("L138-010");
        begin_test("L138-011"); t_disable; end_test("L138-011");
        begin_test("L138-012"); t_exhaustive; end_test("L138-012");
        begin_test("L138-020"); t_xz; end_test("L138-020");
        begin_test("L138-030"); t_zero_delay; end_test("L138-030");
        begin_test("L138-040");
            t_select_2level;
            t_select_3level;
        end_test("L138-040");
        begin_test("L138-041");
            t_enable_2level;
            t_enable_3level;
        end_test("L138-041");
        begin_test("L138-050"); t_pin_order; end_test("L138-050");

        $display("------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS138: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS138: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS138: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS138: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS138: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS138: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls138.vcd");
        $dumpvars(0, tb_sn74ls138);
    end
`endif

endmodule

`default_nettype wire
