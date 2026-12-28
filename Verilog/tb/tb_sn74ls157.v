// Self-checking testbench for sn74ls157; implements test-plan IDs L157-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls157 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls157 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls157_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls157;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam TPLH_DATA = MAX_TIMING ? 14 : 9;
    localparam TPHL_DATA = MAX_TIMING ? 14 : 9;
    localparam TPLH_STROBE = MAX_TIMING ? 20 : 13;
    localparam TPHL_STROBE = MAX_TIMING ? 21 : 14;
    localparam TPLH_SELECT = MAX_TIMING ? 23 : 15;
    localparam TPHL_SELECT = MAX_TIMING ? 27 : 18;
    localparam SETTLE = 27 + 20;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg [3:0] a, b;
    reg e_n, s;
    wire [3:0] z_out;

    reg [3:0] ta, tb;
    reg te_n, ts;
    wire [3:0] tz_out;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls157 dut (
        .e_n(e_n), .s(s),
        .a1(a[0]), .a2(a[1]), .a3(a[2]), .a4(a[3]),
        .b1(b[0]), .b2(b[1]), .b3(b[2]), .b4(b[3]),
        .za(z_out[0]), .zb(z_out[1]), .zc(z_out[2]), .zd(z_out[3])
    );

    sn74ls157 #(
        .T_PLH_DATA(TPLH_DATA), .T_PHL_DATA(TPHL_DATA),
        .T_PLH_STROBE(TPLH_STROBE), .T_PHL_STROBE(TPHL_STROBE),
        .T_PLH_SELECT(TPLH_SELECT), .T_PHL_SELECT(TPHL_SELECT)
    ) dut_timing (
        .e_n(te_n), .s(ts),
        .a1(ta[0]), .a2(ta[1]), .a3(ta[2]), .a4(ta[3]),
        .b1(tb[0]), .b2(tb[1]), .b3(tb[2]), .b4(tb[3]),
        .za(tz_out[0]), .zb(tz_out[1]), .zc(tz_out[2]), .zd(tz_out[3])
    );

    function [3:0] expected_mux;
        input enable_n, select;
        input [3:0] data_a, data_b;
        begin
            if (enable_n === 1'b1)
                expected_mux = 4'b0000;
            else begin
                case (select)
                    1'b0: expected_mux = data_a;
                    1'b1: expected_mux = data_b;
                    default: expected_mux = 4'bxxxx;
                endcase
            end
        end
    endfunction

    task check_bus;
        input [8*8-1:0] id;
        input [3:0] expected;
        input [3:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected={zd,zc,zb,za}=%b actual=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected={zd,zc,zb,za}=%b actual=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: outputs=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: outputs=%b @%0t", id, actual, $time);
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

    task t_select_a;
        begin
            e_n = 1'b0;
            s = 1'b0;
            b = 4'b0000;
            a = 4'b0000;
            #STEP;
            check_bus("L157-010", 4'b0000, z_out);
            a = 4'b1111;
            #STEP;
            check_bus("L157-010", 4'b1111, z_out);
            a = 4'b1010;
            #STEP;
            check_bus("L157-010", 4'b1010, z_out);
            a = 4'b0101;
            #STEP;
            check_bus("L157-010", 4'b0101, z_out);
            a = 4'b1010;
            b = 4'b1111;
            #STEP;
            check_bus("L157-010", 4'b1010, z_out);
        end
    endtask

    task t_select_b;
        begin
            e_n = 1'b0;
            s = 1'b1;
            a = 4'b0000;
            b = 4'b0000;
            #STEP;
            check_bus("L157-011", 4'b0000, z_out);
            b = 4'b1111;
            #STEP;
            check_bus("L157-011", 4'b1111, z_out);
            b = 4'b1010;
            #STEP;
            check_bus("L157-011", 4'b1010, z_out);
            b = 4'b0101;
            #STEP;
            check_bus("L157-011", 4'b0101, z_out);
            a = 4'b1111;
            #STEP;
            check_bus("L157-011", 4'b0101, z_out);
        end
    endtask

    task t_disable;
        integer select_index, a_index, b_index;
        begin
            e_n = 1'b1;
            for (select_index = 0; select_index < 2; select_index = select_index + 1) begin
                s = select_index[0];
                for (a_index = 0; a_index < 2; a_index = a_index + 1) begin
                    if (a_index == 0)
                        a = 4'b1111;
                    else
                        a = 4'b1010;
                    for (b_index = 0; b_index < 2; b_index = b_index + 1) begin
                        if (b_index == 0)
                            b = 4'b1111;
                        else
                            b = 4'b0101;
                        #STEP;
                        check_bus("L157-012", 4'b0000, z_out);
                    end
                end
            end
        end
    endtask

    task xz_disabled_case;
        input integer input_index;
        input value;
        begin
            e_n = 1'b1;
            s = 1'b0;
            a = 4'b1010;
            b = 4'b0101;
            case (input_index)
                0: s = value;
                1: a = {4{value}};
                2: b = {4{value}};
            endcase
            #STEP;
            check_bus("L157-020", 4'b0000, z_out);
        end
    endtask

    task xz_enabled_case;
        input integer select_b;
        input value;
        begin
            e_n = 1'b0;
            if (select_b == 0) begin
                s = 1'b0;
                a = 4'b1010;
                b = {4{value}};
                #STEP;
                check_bus("L157-020", 4'b1010, z_out);
                a = {4{value}};
                b = 4'b0101;
                #STEP;
                check_bus("L157-020", 4'bxxxx, z_out);
            end else begin
                s = 1'b1;
                a = {4{value}};
                b = 4'b0101;
                #STEP;
                check_bus("L157-020", 4'b0101, z_out);
                a = 4'b1010;
                b = {4{value}};
                #STEP;
                check_bus("L157-020", 4'bxxxx, z_out);
            end
        end
    endtask

    task t_xz;
        integer input_index, select_b;
        begin
            for (input_index = 0; input_index < 3; input_index = input_index + 1) begin
                xz_disabled_case(input_index, 1'bx);
                xz_disabled_case(input_index, 1'bz);
            end
            for (select_b = 0; select_b < 2; select_b = select_b + 1) begin
                xz_enabled_case(select_b, 1'bx);
                xz_enabled_case(select_b, 1'bz);
            end
        end
    endtask

    task t_zero_delay;
        begin
            a = 4'b1010;
            b = 4'b0101;
            e_n = 1'b0;
            s = 1'b0;
            #STEP;
            check_bus("L157-030", 4'b1010, z_out);
            s = 1'b1;
            #0.001;
            check_bus("L157-030", 4'b0101, z_out);
            s = 1'b0;
            #0.001;
            check_bus("L157-030", 4'b1010, z_out);
            e_n = 1'b1;
            #0.001;
            check_bus("L157-030", 4'b0000, z_out);
        end
    endtask

    task check_timing_bus;
        input [8*8-1:0] id;
        input integer delay_ns;
        input [3:0] expected_before, expected_after;
        begin
            check_bus(id, expected_before, tz_out);
            #(delay_ns - EPS);
            check_bus(id, expected_before, tz_out);
            #(2 * EPS);
            check_bus(id, expected_after, tz_out);
        end
    endtask

    task t_data_timing;
        begin
            te_n = 1'b0;
            ts = 1'b0;
            ta = 4'b0000;
            tb = 4'b0000;
            #(SETTLE);
            ta = 4'b1111;
            check_timing_bus("L157-040", TPLH_DATA, 4'b0000, 4'b1111);
            #(SETTLE);
            ta = 4'b0000;
            check_timing_bus("L157-040", TPHL_DATA, 4'b1111, 4'b0000);
            #(SETTLE);

            ts = 1'b1;
            #(SETTLE);
            tb = 4'b1111;
            check_timing_bus("L157-040", TPLH_DATA, 4'b0000, 4'b1111);
            #(SETTLE);
            tb = 4'b0000;
            check_timing_bus("L157-040", TPHL_DATA, 4'b1111, 4'b0000);
        end
    endtask

    task t_strobe_timing;
        begin
            ts = 1'b0;
            ta = 4'b1111;
            tb = 4'b0000;
            te_n = 1'b1;
            #(SETTLE);
            te_n = 1'b0;
            check_timing_bus("L157-041", TPLH_STROBE, 4'b0000, 4'b1111);
            #(SETTLE);
            te_n = 1'b1;
            check_timing_bus("L157-041", TPHL_STROBE, 4'b1111, 4'b0000);
        end
    endtask

    task t_select_timing;
        begin
            te_n = 1'b0;
            ta = 4'b0000;
            tb = 4'b1111;
            ts = 1'b0;
            #(SETTLE);
            ts = 1'b1;
            check_timing_bus("L157-042", TPLH_SELECT, 4'b0000, 4'b1111);
            #(SETTLE);
            ts = 1'b0;
            check_timing_bus("L157-042", TPHL_SELECT, 4'b1111, 4'b0000);
        end
    endtask

    task t_independent_channels;
        begin
            e_n = 1'b0;
            a = 4'b1100;
            b = 4'b0011;
            s = 1'b0;
            #STEP;
            check_bus("L157-050", 4'b1100, z_out);
            s = 1'b1;
            #STEP;
            check_bus("L157-050", 4'b0011, z_out);
        end
    endtask

    initial begin
        checks = 0;
        errors = 0;
        logfd = 0;

        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls157_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls157_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open SN74LS157 testbench log.");
            $finish;
        end

        $display("SN74LS157 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd, "SN74LS157 timing profile: %s", MAX_TIMING ? "maximum" : "typical");
        $fdisplay(logfd,
                  "DATA: %0d/%0d ns; STROBE: %0d/%0d ns; SELECT: %0d/%0d ns (tPLH/tPHL)",
                  TPLH_DATA, TPHL_DATA, TPLH_STROBE, TPHL_STROBE,
                  TPLH_SELECT, TPHL_SELECT);

        a = 4'bxxxx;
        b = 4'bxxxx;
        e_n = 1'bx;
        s = 1'bx;
        ta = 4'bxxxx;
        tb = 4'bxxxx;
        te_n = 1'bx;
        ts = 1'bx;
        #STEP;

        begin_test("L157-010"); t_select_a; end_test("L157-010");
        begin_test("L157-011"); t_select_b; end_test("L157-011");
        begin_test("L157-012"); t_disable; end_test("L157-012");
        begin_test("L157-020"); t_xz; end_test("L157-020");
        begin_test("L157-030"); t_zero_delay; end_test("L157-030");
        begin_test("L157-040"); t_data_timing; end_test("L157-040");
        begin_test("L157-041"); t_strobe_timing; end_test("L157-041");
        begin_test("L157-042"); t_select_timing; end_test("L157-042");
        begin_test("L157-050"); t_independent_channels; end_test("L157-050");

        $display("------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS157: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS157: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS157: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS157: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS157: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS157: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls157.vcd");
        $dumpvars(0, tb_sn74ls157);
    end
`endif

endmodule

`default_nettype wire
