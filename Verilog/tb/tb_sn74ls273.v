// Self-checking testbench for sn74ls273; implements test-plan IDs L273-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls273 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls273 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls273_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls273;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam T_PLH = MAX_TIMING ? 27 : 17;
    localparam T_PHL = MAX_TIMING ? 27 : 18;
    localparam T_PHL_CLR = MAX_TIMING ? 27 : 18;
    localparam SETTLE = 35;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg [7:0] d;
    reg cp_clk, mr_n;
    wire [7:0] q;

    reg [7:0] t_d;
    reg t_cp_clk, t_mr_n;
    wire [7:0] t_q;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls273 dut (
        .d1(d[0]), .d2(d[1]), .d3(d[2]), .d4(d[3]),
        .d5(d[4]), .d6(d[5]), .d7(d[6]), .d8(d[7]),
        .cp_clk(cp_clk), .mr_n(mr_n),
        .q1(q[0]), .q2(q[1]), .q3(q[2]), .q4(q[3]),
        .q5(q[4]), .q6(q[5]), .q7(q[6]), .q8(q[7])
    );

    sn74ls273 #(
        .T_PLH(T_PLH), .T_PHL(T_PHL), .T_PHL_CLR(T_PHL_CLR)
    ) dut_timing (
        .d1(t_d[0]), .d2(t_d[1]), .d3(t_d[2]), .d4(t_d[3]),
        .d5(t_d[4]), .d6(t_d[5]), .d7(t_d[6]), .d8(t_d[7]),
        .cp_clk(t_cp_clk), .mr_n(t_mr_n),
        .q1(t_q[0]), .q2(t_q[1]), .q3(t_q[2]), .q4(t_q[3]),
        .q5(t_q[4]), .q6(t_q[5]), .q7(t_q[6]), .q8(t_q[7])
    );

    task check_bus;
        input [8*8-1:0] id;
        input [7:0] expected;
        input [7:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected Q=%b actual Q=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd, "[FAIL] %0s: expected Q=%b actual Q=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: Q=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: Q=%b @%0t", id, actual, $time);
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

    task pulse_clock;
        begin
            cp_clk = 1'b1;
            #STEP;
            cp_clk = 1'b0;
            #STEP;
        end
    endtask

    task pulse_timed_clock;
        begin
            t_cp_clk = 1'b1;
            #STEP;
            t_cp_clk = 1'b0;
            #STEP;
        end
    endtask

    task load_register;
        input [7:0] value;
        begin
            d = value;
            cp_clk = 1'b0;
            #STEP;
            pulse_clock;
        end
    endtask

    task timed_transition;
        input [8*8-1:0] id;
        input [7:0] before_q;
        input [7:0] after_q;
        input integer delay_value;
        begin
            #(delay_value - EPS);
            check_bus(id, before_q, t_q);
            #(2 * EPS);
            check_bus(id, after_q, t_q);
        end
    endtask

    task t_async_reset;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            d = 8'h00;
            #STEP;
            check_bus("L273-010", 8'h00, q);
            mr_n = 1'b1;
            load_register(8'hff);
            check_bus("L273-010", 8'hff, q);
            mr_n = 1'b0;
            #STEP;
            check_bus("L273-010", 8'h00, q);
            mr_n = 1'b1;
            d = 8'haa;
            #STEP;
            check_bus("L273-010", 8'h00, q);

            load_register(8'hff);
            cp_clk = 1'b1;
            #STEP;
            check_bus("L273-010", 8'hff, q);
            mr_n = 1'b0;
            #STEP;
            check_bus("L273-010", 8'h00, q);
            mr_n = 1'b1;
            d = 8'haa;
            #STEP;
            check_bus("L273-010", 8'h00, q);
            cp_clk = 1'b0;
            #STEP;
        end
    endtask

    task t_clock_capture;
        integer sample_index;
        reg [7:0] samples [0:5];
        begin
            samples[0] = 8'h00;
            samples[1] = 8'hff;
            samples[2] = 8'haa;
            samples[3] = 8'h55;
            samples[4] = 8'h0f;
            samples[5] = 8'hf0;
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            for (sample_index = 0; sample_index < 6; sample_index = sample_index + 1) begin
                d = samples[sample_index];
                #STEP;
                pulse_clock;
                check_bus("L273-011", samples[sample_index], q);
            end
        end
    endtask

    task t_hold_on_falling_and_static_clock;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            load_register(8'haa);
            cp_clk = 1'b1;
            #STEP;
            d = 8'h55;
            #STEP;
            check_bus("L273-012", 8'haa, q);
            cp_clk = 1'b0;
            #STEP;
            check_bus("L273-012", 8'haa, q);
            d = 8'hff;
            #STEP;
            check_bus("L273-012", 8'haa, q);
        end
    endtask

    task t_unknown_inputs;
        integer unknown_kind;
        integer bit_index;
        reg [7:0] unknown_data;
        reg [7:0] expected;
        begin
            cp_clk = 1'b0;
            mr_n = 1'b0;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0)
                    unknown_data = 8'hxx;
                else
                    unknown_data = 8'hzz;
                d = unknown_data;
                #STEP;
                check_bus("L273-020", 8'h00, q);
            end

            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                    mr_n = 1'b0;
                    cp_clk = 1'b0;
                    d = 8'h00;
                    #STEP;
                    mr_n = 1'b1;
                    if (unknown_kind == 0)
                        d[bit_index] = 1'bx;
                    else
                        d[bit_index] = 1'bz;
                    expected = 8'h00;
                    expected[bit_index] = 1'bx;
                    #STEP;
                    pulse_clock;
                    check_bus("L273-020", expected, q);
                    mr_n = 1'b0;
                    #STEP;
                    check_bus("L273-020", 8'h00, q);
                end
            end
        end
    endtask

    task t_zero_delay;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #0.001;
            check_bus("L273-030", 8'h00, q);
            mr_n = 1'b1;
            d = 8'haa;
            cp_clk = 1'b1;
            #0.001;
            check_bus("L273-030", 8'haa, q);
            cp_clk = 1'b0;
            #0.001;
            d = 8'h55;
            cp_clk = 1'b1;
            #0.001;
            check_bus("L273-030", 8'h55, q);
            cp_clk = 1'b0;
        end
    endtask

    task t_clear_timing;
        begin
            t_cp_clk = 1'b0;
            t_mr_n = 1'b0;
            t_d = 8'h00;
            #(T_PHL_CLR + 1);
            check_bus("L273-040", 8'h00, t_q);
            t_mr_n = 1'b1;
            t_d = 8'hff;
            #STEP;
            pulse_timed_clock;
            #(SETTLE);
            check_bus("L273-040", 8'hff, t_q);

            t_mr_n = 1'b0;
            #(T_PHL_CLR - EPS);
            check_bus("L273-040", 8'hff, t_q);
            #(2 * EPS);
            check_bus("L273-040", 8'h00, t_q);
            t_mr_n = 1'b1;
        end
    endtask

    task t_clock_timing;
        begin
            t_cp_clk = 1'b0;
            t_mr_n = 1'b0;
            t_d = 8'h00;
            #(T_PHL_CLR + 1);
            t_mr_n = 1'b1;

            t_d = 8'hff;
            #STEP;
            t_cp_clk = 1'b1;
            timed_transition("L273-041", 8'h00, 8'hff, T_PLH);
            t_cp_clk = 1'b0;
            #(SETTLE);

            t_d = 8'h00;
            #STEP;
            t_cp_clk = 1'b1;
            timed_transition("L273-041", 8'hff, 8'h00, T_PHL);
            t_cp_clk = 1'b0;
        end
    endtask

    task t_bit_order;
        integer bit_index;
        reg [7:0] walking_one;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                walking_one = 8'h01 << bit_index;
                d = walking_one;
                #STEP;
                pulse_clock;
                check_bus("L273-050", walking_one, q);
            end
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls273_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls273_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS273: MAX_TIMING=%0d", MAX_TIMING);

        checks = 0;
        errors = 0;
        d = 8'h00;
        cp_clk = 1'b0;
        mr_n = 1'b1;
        t_d = 8'h00;
        t_cp_clk = 1'b0;
        t_mr_n = 1'b1;
        #STEP;

        begin_test("L273-010"); t_async_reset; end_test("L273-010");
        begin_test("L273-011"); t_clock_capture; end_test("L273-011");
        begin_test("L273-012"); t_hold_on_falling_and_static_clock; end_test("L273-012");
        begin_test("L273-020"); t_unknown_inputs; end_test("L273-020");
        begin_test("L273-030"); t_zero_delay; end_test("L273-030");
        begin_test("L273-040"); t_clear_timing; end_test("L273-040");
        begin_test("L273-041"); t_clock_timing; end_test("L273-041");
        begin_test("L273-050"); t_bit_order; end_test("L273-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS273: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS273: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS273: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS273: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS273: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS273: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls273.vcd");
        $dumpvars(0, tb_sn74ls273);
    end
`endif

endmodule

`default_nettype wire
