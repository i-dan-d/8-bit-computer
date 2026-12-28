// Self-checking testbench for sn74ls173; implements test-plan IDs L173-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls173 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls173 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls173_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls173;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam T_CP_Q_PLH = MAX_TIMING ? 25 : 17;
    localparam T_CP_Q_PHL = MAX_TIMING ? 30 : 22;
    localparam T_CLR_Q_PHL = MAX_TIMING ? 35 : 26;
    localparam T_PZH = MAX_TIMING ? 23 : 15;
    localparam T_PZL = MAX_TIMING ? 27 : 18;
    localparam T_PHZ = MAX_TIMING ? 20 : 11;
    localparam T_PLZ = MAX_TIMING ? 17 : 11;
    localparam SETTLE = 40;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg mr, cp_clk;
    reg e1_n, e2_n, oe1_n, oe2_n;
    reg [3:0] d;
    wire [3:0] q;

    reg t_mr, t_cp_clk;
    reg t_e1_n, t_e2_n, t_oe1_n, t_oe2_n;
    reg [3:0] t_d;
    wire [3:0] t_q;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls173 dut (
        .mr(mr), .cp_clk(cp_clk), .e1_n(e1_n), .e2_n(e2_n),
        .oe1_n(oe1_n), .oe2_n(oe2_n),
        .d1(d[0]), .d2(d[1]), .d3(d[2]), .d4(d[3]),
        .q1(q[0]), .q2(q[1]), .q3(q[2]), .q4(q[3])
    );

    sn74ls173 #(
        .T_CP_Q_PLH(T_CP_Q_PLH), .T_CP_Q_PHL(T_CP_Q_PHL),
        .T_CLR_Q_PHL(T_CLR_Q_PHL),
        .T_PZH(T_PZH), .T_PZL(T_PZL), .T_PHZ(T_PHZ), .T_PLZ(T_PLZ)
    ) dut_timing (
        .mr(t_mr), .cp_clk(t_cp_clk), .e1_n(t_e1_n), .e2_n(t_e2_n),
        .oe1_n(t_oe1_n), .oe2_n(t_oe2_n),
        .d1(t_d[0]), .d2(t_d[1]), .d3(t_d[2]), .d4(t_d[3]),
        .q1(t_q[0]), .q2(t_q[1]), .q3(t_q[2]), .q4(t_q[3])
    );

    task check_bus;
        input [8*8-1:0] id;
        input [3:0] expected;
        input [3:0] actual;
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
        input [3:0] load_value;
        begin
            d = load_value;
            e1_n = 1'b0;
            e2_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            pulse_clock;
        end
    endtask

    task timed_data_transition;
        input [8*8-1:0] id;
        input [3:0] before_q;
        input [3:0] after_q;
        input [3:0] after_rise_q;
        begin
            #(T_CP_Q_PLH - EPS);
            check_bus(id, before_q, t_q);
            #(2 * EPS);
            check_bus(id, after_rise_q, t_q);
            #(T_CP_Q_PHL - T_CP_Q_PLH - 2 * EPS);
            check_bus(id, after_rise_q, t_q);
            #(2 * EPS);
            check_bus(id, after_q, t_q);
        end
    endtask

    task t_async_clear;
        begin
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            mr = 1'b1;
            cp_clk = 1'b0;
            #STEP;
            mr = 1'b0;
            load_register(4'b1010);
            check_bus("L173-010", 4'b1010, q);

            mr = 1'b1;
            #STEP;
            check_bus("L173-010", 4'b0000, q);
            mr = 1'b0;
            #STEP;
            load_register(4'b1010);
            cp_clk = 1'b1;
            #STEP;
            check_bus("L173-010", 4'b1010, q);
            mr = 1'b1;
            #STEP;
            check_bus("L173-010", 4'b0000, q);
            mr = 1'b0;
            cp_clk = 1'b0;
            #STEP;
        end
    endtask

    task t_synchronous_load;
        integer data_index;
        reg [3:0] expected_q;
        reg [3:0] values [0:3];
        begin
            values[0] = 4'b1010;
            values[1] = 4'b0101;
            values[2] = 4'b1111;
            values[3] = 4'b0000;
            mr = 1'b1;
            cp_clk = 1'b0;
            #STEP;
            mr = 1'b0;
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            e1_n = 1'b0;
            e2_n = 1'b0;
            expected_q = 4'b0000;
            for (data_index = 0; data_index < 4; data_index = data_index + 1) begin
                d = values[data_index];
                #STEP;
                check_bus("L173-011", expected_q, q);
                pulse_clock;
                expected_q = values[data_index];
                check_bus("L173-011", expected_q, q);
                #STEP;
                check_bus("L173-011", expected_q, q);
            end
        end
    endtask

    task t_hold;
        integer control;
        integer edge_number;
        begin
            mr = 1'b1;
            cp_clk = 1'b0;
            #STEP;
            mr = 1'b0;
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            load_register(4'b1010);
            d = 4'b0101;
            for (control = 1; control < 4; control = control + 1) begin
                e1_n = control[1];
                e2_n = control[0];
                for (edge_number = 0; edge_number < 2; edge_number = edge_number + 1) begin
                    pulse_clock;
                    check_bus("L173-012", 4'b1010, q);
                end
            end
        end
    endtask

    task t_output_enable;
        integer control;
        begin
            mr = 1'b1;
            cp_clk = 1'b0;
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            #STEP;
            mr = 1'b0;
            load_register(4'b1010);
            for (control = 1; control < 4; control = control + 1) begin
                {oe1_n, oe2_n} = control[1:0];
                #STEP;
                check_bus("L173-020", 4'bzzzz, q);
                oe1_n = 1'b0;
                oe2_n = 1'b0;
                #STEP;
                check_bus("L173-020", 4'b1010, q);
            end
        end
    endtask

    task t_unknown_inputs;
        integer unknown_kind;
        begin
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            cp_clk = 1'b0;
            mr = 1'b1;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0) begin
                    d = 4'bxxxx;
                    e1_n = 1'bx;
                    e2_n = 1'bx;
                end else begin
                    d = 4'bzzzz;
                    e1_n = 1'bz;
                    e2_n = 1'bz;
                end
                #STEP;
                check_bus("L173-021", 4'b0000, q);
            end

            mr = 1'b0;
            e1_n = 1'b0;
            e2_n = 1'b0;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0)
                    d = 4'bxxxx;
                else
                    d = 4'bzzzz;
                pulse_clock;
                check_bus("L173-021", 4'bxxxx, q);
                mr = 1'b1;
                #STEP;
                check_bus("L173-021", 4'b0000, q);
                mr = 1'b0;
                #STEP;
            end
        end
    endtask

    task t_zero_delay;
        begin
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            cp_clk = 1'b0;
            mr = 1'b1;
            #0.001;
            check_bus("L173-030", 4'b0000, q);
            mr = 1'b0;
            load_register(4'b1100);
            #0.001;
            check_bus("L173-030", 4'b1100, q);
            oe1_n = 1'b1;
            #0.001;
            check_bus("L173-030", 4'bzzzz, q);
            oe1_n = 1'b0;
            #0.001;
            check_bus("L173-030", 4'b1100, q);
        end
    endtask

    task t_clock_and_clear_timing;
        begin
            t_oe1_n = 1'b0;
            t_oe2_n = 1'b0;
            t_cp_clk = 1'b0;
            t_mr = 1'b1;
            t_e1_n = 1'b1;
            t_e2_n = 1'b1;
            t_d = 4'b0000;
            #(T_CLR_Q_PHL + 1);
            check_bus("L173-040", 4'b0000, t_q);
            t_mr = 1'b0;
            t_e1_n = 1'b0;
            t_e2_n = 1'b0;
            t_d = 4'b1010;
            #STEP;
            t_cp_clk = 1'b1;
            timed_data_transition("L173-040", 4'b0000, 4'b1010, 4'b1010);
            t_cp_clk = 1'b0;
            #(SETTLE);

            t_d = 4'b0101;
            #STEP;
            t_cp_clk = 1'b1;
            timed_data_transition("L173-040", 4'b1010, 4'b0101, 4'b1111);
            t_cp_clk = 1'b0;
            #(SETTLE);

            t_mr = 1'b1;
            #(T_CLR_Q_PHL - EPS);
            check_bus("L173-040", 4'b0101, t_q);
            #(2 * EPS);
            check_bus("L173-040", 4'b0000, t_q);
            t_mr = 1'b0;
        end
    endtask

    task t_output_timing;
        reg [3:0] after_first_disable;
        begin
            t_oe1_n = 1'b0;
            t_oe2_n = 1'b0;
            t_cp_clk = 1'b0;
            t_mr = 1'b1;
            t_e1_n = 1'b1;
            t_e2_n = 1'b1;
            #(T_CLR_Q_PHL + 1);
            t_mr = 1'b0;
            t_e1_n = 1'b0;
            t_e2_n = 1'b0;
            t_d = 4'b1010;
            #STEP;
            pulse_timed_clock;
            #(SETTLE);
            check_bus("L173-041", 4'b1010, t_q);

            t_oe1_n = 1'b1;
            if (T_PHZ < T_PLZ)
                after_first_disable = 4'bz0z0;
            else if (T_PLZ < T_PHZ)
                after_first_disable = 4'b1z1z;
            else
                after_first_disable = 4'bzzzz;

            if (T_PHZ <= T_PLZ) begin
                #(T_PHZ - EPS);
                check_bus("L173-041", 4'b1010, t_q);
                #(2 * EPS);
                check_bus("L173-041", after_first_disable, t_q);
                if (T_PLZ > T_PHZ) begin
                    #(T_PLZ - T_PHZ - 2 * EPS);
                    check_bus("L173-041", after_first_disable, t_q);
                    #(2 * EPS);
                    check_bus("L173-041", 4'bzzzz, t_q);
                end
            end else begin
                #(T_PLZ - EPS);
                check_bus("L173-041", 4'b1010, t_q);
                #(2 * EPS);
                check_bus("L173-041", after_first_disable, t_q);
                #(T_PHZ - T_PLZ - 2 * EPS);
                check_bus("L173-041", after_first_disable, t_q);
                #(2 * EPS);
                check_bus("L173-041", 4'bzzzz, t_q);
            end

            t_oe1_n = 1'b0;
            #(T_PZH - EPS);
            check_bus("L173-041", 4'bzzzz, t_q);
            #(2 * EPS);
            check_bus("L173-041", 4'b1z1z, t_q);
            #(T_PZL - T_PZH - 2 * EPS);
            check_bus("L173-041", 4'b1z1z, t_q);
            #(2 * EPS);
            check_bus("L173-041", 4'b1010, t_q);
        end
    endtask

    task t_bit_order;
        begin
            oe1_n = 1'b0;
            oe2_n = 1'b0;
            mr = 1'b1;
            cp_clk = 1'b0;
            #STEP;
            mr = 1'b0;
            load_register(4'b0001);
            check_bus("L173-050", 4'b0001, q);
            load_register(4'b1000);
            check_bus("L173-050", 4'b1000, q);
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls173_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls173_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS173: MAX_TIMING=%0d", MAX_TIMING);

        checks = 0;
        errors = 0;
        mr = 1'b0;
        cp_clk = 1'b0;
        e1_n = 1'b1;
        e2_n = 1'b1;
        oe1_n = 1'b1;
        oe2_n = 1'b1;
        d = 4'b0000;
        t_mr = 1'b0;
        t_cp_clk = 1'b0;
        t_e1_n = 1'b1;
        t_e2_n = 1'b1;
        t_oe1_n = 1'b1;
        t_oe2_n = 1'b1;
        t_d = 4'b0000;
        #STEP;

        begin_test("L173-010"); t_async_clear; end_test("L173-010");
        begin_test("L173-011"); t_synchronous_load; end_test("L173-011");
        begin_test("L173-012"); t_hold; end_test("L173-012");
        begin_test("L173-020"); t_output_enable; end_test("L173-020");
        begin_test("L173-021"); t_unknown_inputs; end_test("L173-021");
        begin_test("L173-030"); t_zero_delay; end_test("L173-030");
        begin_test("L173-040"); t_clock_and_clear_timing; end_test("L173-040");
        begin_test("L173-041"); t_output_timing; end_test("L173-041");
        begin_test("L173-050"); t_bit_order; end_test("L173-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS173: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS173: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS173: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS173: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS173: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS173: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls173.vcd");
        $dumpvars(0, tb_sn74ls173);
    end
`endif

endmodule

`default_nettype wire
