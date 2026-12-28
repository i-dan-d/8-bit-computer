// Self-checking testbench for sn74ls161; implements test-plan IDs L161-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls161 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls161 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls161_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls161;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam T_CP_Q_PLH = MAX_TIMING ? 24 : 13;
    localparam T_CP_Q_PHL = MAX_TIMING ? 27 : 18;
    localparam T_CP_TC_PLH = MAX_TIMING ? 35 : 20;
    localparam T_CP_TC_PHL = MAX_TIMING ? 35 : 18;
    localparam T_CET_TC_PLH = MAX_TIMING ? 14 : 9;
    localparam T_CET_TC_PHL = MAX_TIMING ? 14 : 9;
    localparam T_MR_Q_PHL = MAX_TIMING ? 28 : 20;
    localparam SETTLE = 55;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg mr_n, cp_clk, cet, cep, pe_n;
    reg d1, d2, d3, d4;
    wire q1, q2, q3, q4, tc;

    reg t_mr_n, t_cp_clk, t_cet, t_cep, t_pe_n;
    reg t_d1, t_d2, t_d3, t_d4;
    wire t_q1, t_q2, t_q3, t_q4, t_tc;

    wire [3:0] q = {q4, q3, q2, q1};
    wire [3:0] t_q = {t_q4, t_q3, t_q2, t_q1};
    reg [3:0] t_d;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    sn74ls161 dut (
        .mr_n(mr_n), .cp_clk(cp_clk), .cet(cet), .cep(cep), .pe_n(pe_n),
        .d1(d1), .d2(d2), .d3(d3), .d4(d4),
        .q1(q1), .q2(q2), .q3(q3), .q4(q4), .tc(tc)
    );

    sn74ls161 #(
        .T_CP_Q_PLH(T_CP_Q_PLH), .T_CP_Q_PHL(T_CP_Q_PHL),
        .T_CP_TC_PLH(T_CP_TC_PLH), .T_CP_TC_PHL(T_CP_TC_PHL),
        .T_CET_TC_PLH(T_CET_TC_PLH), .T_CET_TC_PHL(T_CET_TC_PHL),
        .T_MR_Q_PHL(T_MR_Q_PHL)
    ) dut_timing (
        .mr_n(t_mr_n), .cp_clk(t_cp_clk), .cet(t_cet), .cep(t_cep), .pe_n(t_pe_n),
        .d1(t_d1), .d2(t_d2), .d3(t_d3), .d4(t_d4),
        .q1(t_q1), .q2(t_q2), .q3(t_q3), .q4(t_q4), .tc(t_tc)
    );

    task check_state;
        input [8*8-1:0] id;
        input [3:0] expected_q;
        input expected_tc;
        input [3:0] actual_q;
        input actual_tc;
        begin
            checks = checks + 1;
            if (actual_q !== expected_q || actual_tc !== expected_tc) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected Q=%b TC=%b actual Q=%b TC=%b @%0t",
                         id, expected_q, expected_tc, actual_q, actual_tc, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected Q=%b TC=%b actual Q=%b TC=%b @%0t",
                          id, expected_q, expected_tc, actual_q, actual_tc, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: Q=%b TC=%b @%0t",
                         id, actual_q, actual_tc, $time);
                $fdisplay(logfd, "[ ok ] %0s: Q=%b TC=%b @%0t",
                          id, actual_q, actual_tc, $time);
            end
        end
    endtask

    task check_q;
        input [8*8-1:0] id;
        input [3:0] expected_q;
        input [3:0] actual_q;
        begin
            checks = checks + 1;
            if (actual_q !== expected_q) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected Q=%b actual Q=%b @%0t",
                         id, expected_q, actual_q, $time);
                $fdisplay(logfd, "[FAIL] %0s: expected Q=%b actual Q=%b @%0t",
                          id, expected_q, actual_q, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: Q=%b @%0t", id, actual_q, $time);
                $fdisplay(logfd, "[ ok ] %0s: Q=%b @%0t", id, actual_q, $time);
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

    task load_counter;
        input [3:0] load_value;
        begin
            {d4, d3, d2, d1} = load_value;
            pe_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            pulse_clock;
            pe_n = 1'b1;
        end
    endtask

    task timed_clock_transition;
        input [8*8-1:0] id;
        input [3:0] q_before;
        input tc_before;
        input [3:0] q_after;
        input tc_after;
        input integer q_delay;
        input integer tc_delay;
        begin
            if (q_delay <= tc_delay) begin
                #(q_delay - EPS);
                check_state(id, q_before, tc_before, t_q, t_tc);
                #(2 * EPS);
                check_state(id, q_after,
                            (q_delay == tc_delay) ? tc_after : tc_before,
                            t_q, t_tc);
                if (tc_delay > q_delay) begin
                    #(tc_delay - q_delay - 2 * EPS);
                    check_state(id, q_after, tc_before, t_q, t_tc);
                    #(2 * EPS);
                    check_state(id, q_after, tc_after, t_q, t_tc);
                end
            end else begin
                #(tc_delay - EPS);
                check_state(id, q_before, tc_before, t_q, t_tc);
                #(2 * EPS);
                check_state(id,
                            (tc_delay == q_delay) ? q_after : q_before,
                            tc_after, t_q, t_tc);
                if (q_delay > tc_delay) begin
                    #(q_delay - tc_delay - 2 * EPS);
                    check_state(id, q_before, tc_after, t_q, t_tc);
                    #(2 * EPS);
                    check_state(id, q_after, tc_after, t_q, t_tc);
                end
            end
        end
    endtask

    task t_async_reset;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            check_state("L161-010", 4'b0000, 1'b0, q, tc);
            mr_n = 1'b1;
            #STEP;

            load_counter(4'b1010);
            check_state("L161-010", 4'b1010, 1'b0, q, tc);
            mr_n = 1'b0;
            #STEP;
            check_state("L161-010", 4'b0000, 1'b0, q, tc);
            mr_n = 1'b1;
            #STEP;

            load_counter(4'b1010);
            cp_clk = 1'b1;
            #STEP;
            check_state("L161-010", 4'b1010, 1'b0, q, tc);
            mr_n = 1'b0;
            #STEP;
            check_state("L161-010", 4'b0000, 1'b0, q, tc);
            mr_n = 1'b1;
            cp_clk = 1'b0;
            #STEP;
        end
    endtask

    task t_parallel_load;
        integer control;
        integer data_index;
        reg [3:0] expected_q;
        reg [3:0] values [0:3];
        begin
            values[0] = 4'b1010;
            values[1] = 4'b0101;
            values[2] = 4'b1111;
            values[3] = 4'b0000;
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            pe_n = 1'b0;
            expected_q = 4'b0000;
            for (control = 0; control < 2; control = control + 1) begin
                cep = control[0];
                cet = control[0];
                for (data_index = 0; data_index < 4; data_index = data_index + 1) begin
                    {d4, d3, d2, d1} = values[data_index];
                    #STEP;
                    check_state("L161-011", expected_q,
                                cet & (&expected_q), q, tc);
                    pulse_clock;
                    expected_q = values[data_index];
                    check_state("L161-011", values[data_index],
                                cet & (&values[data_index]), q, tc);
                    #STEP;
                    check_state("L161-011", values[data_index],
                                cet & (&values[data_index]), q, tc);
                end
            end
            pe_n = 1'b1;
        end
    endtask

    task t_count_wrap;
        integer edge_number;
        reg [3:0] expected_q;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            pe_n = 1'b1;
            cep = 1'b1;
            cet = 1'b1;
            for (edge_number = 1; edge_number <= 17; edge_number = edge_number + 1) begin
                pulse_clock;
                expected_q = edge_number % 16;
                check_state("L161-012", expected_q,
                            (expected_q == 4'b1111), q, tc);
            end
        end
    endtask

    task t_hold_and_terminal_count;
        integer control;
        integer edge_number;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            load_counter(4'b1111);
            pe_n = 1'b1;
            for (control = 0; control < 3; control = control + 1) begin
                case (control)
                    0: begin cep = 1'b0; cet = 1'b0; end
                    1: begin cep = 1'b0; cet = 1'b1; end
                    2: begin cep = 1'b1; cet = 1'b0; end
                endcase
                for (edge_number = 0; edge_number < 2; edge_number = edge_number + 1) begin
                    pulse_clock;
                    check_state("L161-013", 4'b1111, cet, q, tc);
                end
            end
        end
    endtask

    task t_unknown_inputs;
        integer unknown_kind;
        reg [3:0] unknown_data;
        reg unknown_control;
        begin
            cp_clk = 1'b0;
            mr_n = 1'b0;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0) begin
                    unknown_data = 4'bxxxx;
                    unknown_control = 1'bx;
                end else begin
                    unknown_data = 4'bzzzz;
                    unknown_control = 1'bz;
                end
                {d4, d3, d2, d1} = unknown_data;
                pe_n = unknown_control;
                cep = unknown_control;
                cet = unknown_control;
                #STEP;
                check_state("L161-020", 4'b0000, 1'b0, q, tc);
            end

            mr_n = 1'b1;
            pe_n = 1'b0;
            cep = 1'b1;
            cet = 1'b0;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0)
                    {d4, d3, d2, d1} = 4'bxxxx;
                else
                    {d4, d3, d2, d1} = 4'bzzzz;
                pulse_clock;
                check_state("L161-020", 4'bxxxx, 1'b0, q, tc);
                mr_n = 1'b0;
                #STEP;
                check_state("L161-020", 4'b0000, 1'b0, q, tc);
                mr_n = 1'b1;
                #STEP;
            end
        end
    endtask

    task t_zero_delay;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #0.001;
            check_state("L161-030", 4'b0000, 1'b0, q, tc);
            mr_n = 1'b1;
            pe_n = 1'b0;
            {d4, d3, d2, d1} = 4'b1110;
            cp_clk = 1'b1;
            #0.001;
            check_state("L161-030", 4'b1110, 1'b0, q, tc);
            pe_n = 1'b1;
            cep = 1'b1;
            cet = 1'b1;
            cp_clk = 1'b0;
            #0.001;
            cp_clk = 1'b1;
            #0.001;
            check_state("L161-030", 4'b1111, 1'b1, q, tc);
            cp_clk = 1'b0;
            #0.001;
            cp_clk = 1'b1;
            #0.001;
            check_state("L161-030", 4'b0000, 1'b0, q, tc);
            cp_clk = 1'b0;
        end
    endtask

    task t_clock_timing;
        begin
            t_cp_clk = 1'b0;
            t_mr_n = 1'b0;
            t_pe_n = 1'b1;
            t_cep = 1'b1;
            t_cet = 1'b1;
            t_d = 4'b0000;
            {t_d4, t_d3, t_d2, t_d1} = t_d;
            #(T_MR_Q_PHL + 1);
            check_state("L161-040", 4'b0000, 1'b0, t_q, t_tc);
            t_mr_n = 1'b1;
            t_pe_n = 1'b0;
            t_d = 4'b1110;
            {t_d4, t_d3, t_d2, t_d1} = t_d;
            #STEP;
            pulse_timed_clock;
            #(SETTLE);
            check_state("L161-040", 4'b1110, 1'b0, t_q, t_tc);
            t_pe_n = 1'b1;

            #STEP;
            t_cp_clk = 1'b1;
            timed_clock_transition("L161-040", 4'b1110, 1'b0,
                                   4'b1111, 1'b1,
                                   T_CP_Q_PLH, T_CP_TC_PLH);
            t_cp_clk = 1'b0;
            #(SETTLE);

            t_cp_clk = 1'b1;
            timed_clock_transition("L161-040", 4'b1111, 1'b1,
                                   4'b0000, 1'b0,
                                   T_CP_Q_PHL, T_CP_TC_PHL);
            t_cp_clk = 1'b0;
            #(SETTLE);
        end
    endtask

    task t_control_and_reset_timing;
        begin
            t_cp_clk = 1'b0;
            t_mr_n = 1'b0;
            t_pe_n = 1'b1;
            t_cep = 1'b0;
            t_cet = 1'b0;
            t_d = 4'b0000;
            {t_d4, t_d3, t_d2, t_d1} = t_d;
            #(T_MR_Q_PHL + 1);
            t_mr_n = 1'b1;
            t_pe_n = 1'b0;
            t_d = 4'b1111;
            {t_d4, t_d3, t_d2, t_d1} = t_d;
            #STEP;
            pulse_timed_clock;
            #(SETTLE);
            check_state("L161-041", 4'b1111, 1'b0, t_q, t_tc);
            t_pe_n = 1'b1;

            t_cet = 1'b1;
            #(T_CET_TC_PLH - EPS);
            check_state("L161-041", 4'b1111, 1'b0, t_q, t_tc);
            #(2 * EPS);
            check_state("L161-041", 4'b1111, 1'b1, t_q, t_tc);
            t_cet = 1'b0;
            #(T_CET_TC_PHL - EPS);
            check_state("L161-041", 4'b1111, 1'b1, t_q, t_tc);
            #(2 * EPS);
            check_state("L161-041", 4'b1111, 1'b0, t_q, t_tc);

            t_cet = 1'b1;
            #(T_CET_TC_PLH + 1);
            t_mr_n = 1'b0;
            #(T_MR_Q_PHL - EPS);
            check_q("L161-041", 4'b1111, t_q);
            #(2 * EPS);
            check_q("L161-041", 4'b0000, t_q);
        end
    endtask

    task t_bit_order;
        begin
            mr_n = 1'b0;
            cp_clk = 1'b0;
            #STEP;
            mr_n = 1'b1;
            load_counter(4'b0001);
            pe_n = 1'b1;
            cep = 1'b1;
            cet = 1'b1;
            pulse_clock;
            check_state("L161-050", 4'b0010, 1'b0, q, tc);

            pe_n = 1'b0;
            load_counter(4'b1000);
            pe_n = 1'b1;
            pulse_clock;
            check_state("L161-050", 4'b1001, 1'b0, q, tc);
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls161_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls161_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS161: MAX_TIMING=%0d", MAX_TIMING);

        checks = 0;
        errors = 0;
        mr_n = 1'b1;
        cp_clk = 1'b0;
        cet = 1'b0;
        cep = 1'b0;
        pe_n = 1'b1;
        d1 = 1'b0;
        d2 = 1'b0;
        d3 = 1'b0;
        d4 = 1'b0;
        t_mr_n = 1'b1;
        t_cp_clk = 1'b0;
        t_cet = 1'b0;
        t_cep = 1'b0;
        t_pe_n = 1'b1;
        t_d1 = 1'b0;
        t_d2 = 1'b0;
        t_d3 = 1'b0;
        t_d4 = 1'b0;
        #STEP;

        begin_test("L161-010"); t_async_reset; end_test("L161-010");
        begin_test("L161-011"); t_parallel_load; end_test("L161-011");
        begin_test("L161-012"); t_count_wrap; end_test("L161-012");
        begin_test("L161-013"); t_hold_and_terminal_count; end_test("L161-013");
        begin_test("L161-020"); t_unknown_inputs; end_test("L161-020");
        begin_test("L161-030"); t_zero_delay; end_test("L161-030");
        begin_test("L161-040"); t_clock_timing; end_test("L161-040");
        begin_test("L161-041"); t_control_and_reset_timing; end_test("L161-041");
        begin_test("L161-050"); t_bit_order; end_test("L161-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS161: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS161: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS161: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS161: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS161: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS161: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls161.vcd");
        $dumpvars(0, tb_sn74ls161);
    end
`endif

endmodule

`default_nettype wire
