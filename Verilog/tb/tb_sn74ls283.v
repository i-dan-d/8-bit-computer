// Self-checking testbench for sn74ls283; implements test-plan IDs L283-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls283 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls283 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls283_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls283;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam T_C0_S_PLH = MAX_TIMING ? 24 : 16;
    localparam T_C0_S_PHL = MAX_TIMING ? 24 : 15;
    localparam T_AB_S_PLH = MAX_TIMING ? 24 : 15;
    localparam T_AB_S_PHL = MAX_TIMING ? 24 : 15;
    localparam T_C0_C4_PLH = MAX_TIMING ? 17 : 11;
    localparam T_C0_C4_PHL = MAX_TIMING ? 22 : 11;
    localparam T_AB_C4_PLH = MAX_TIMING ? 17 : 11;
    localparam T_AB_C4_PHL = MAX_TIMING ? 17 : 12;
    localparam SETTLE = 30;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg c0;
    reg [3:0] a, b;
    wire c4;
    wire [3:0] s;
    wire [4:0] result = {c4, s};

    reg t_c0;
    reg [3:0] t_a, t_b;
    wire t_c4;
    wire [3:0] t_s;
    wire [4:0] t_result = {t_c4, t_s};

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;
    integer exhaustive_vectors;

    sn74ls283 dut (
        .c0(c0),
        .a1(a[0]), .a2(a[1]), .a3(a[2]), .a4(a[3]),
        .b1(b[0]), .b2(b[1]), .b3(b[2]), .b4(b[3]),
        .c4(c4), .s1(s[0]), .s2(s[1]), .s3(s[2]), .s4(s[3])
    );

    sn74ls283 #(
        .T_PLH_C0_2_S(T_C0_S_PLH), .T_PHL_C0_2_S(T_C0_S_PHL),
        .T_PLH_AB_2_S(T_AB_S_PLH), .T_PHL_AB_2_S(T_AB_S_PHL),
        .T_PLH_C0_2_C4(T_C0_C4_PLH), .T_PHL_C0_2_C4(T_C0_C4_PHL),
        .T_PLH_AB_2_C4(T_AB_C4_PLH), .T_PHL_AB_2_C4(T_AB_C4_PHL)
    ) dut_timing (
        .c0(t_c0),
        .a1(t_a[0]), .a2(t_a[1]), .a3(t_a[2]), .a4(t_a[3]),
        .b1(t_b[0]), .b2(t_b[1]), .b3(t_b[2]), .b4(t_b[3]),
        .c4(t_c4), .s1(t_s[0]), .s2(t_s[1]), .s3(t_s[2]), .s4(t_s[3])
    );

    task check_result;
        input [8*8-1:0] id;
        input [4:0] expected;
        input [4:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: c0=%b A=%b B=%b expected={c4,S}=%b actual=%b @%0t",
                         id, c0, a, b, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: c0=%b A=%b B=%b expected={c4,S}=%b actual=%b @%0t",
                          id, c0, a, b, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: {c4,S}=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: {c4,S}=%b @%0t",
                          id, actual, $time);
            end
        end
    endtask

    task check_timed_result;
        input [8*8-1:0] id;
        input [4:0] expected;
        input [4:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected={c4,S}=%b actual=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected={c4,S}=%b actual=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: {c4,S}=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: {c4,S}=%b @%0t",
                          id, actual, $time);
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

    task set_inputs;
        input [8:0] vector;
        begin
            c0 = vector[8];
            a = vector[7:4];
            b = vector[3:0];
        end
    endtask

    task t_boundary_cases;
        begin
            c0 = 1'b0; a = 4'h0; b = 4'h0; #STEP;
            check_result("L283-010", 5'd0, result);
            c0 = 1'b1; a = 4'h0; b = 4'h0; #STEP;
            check_result("L283-010", 5'd1, result);
            c0 = 1'b0; a = 4'hf; b = 4'h0; #STEP;
            check_result("L283-010", 5'd15, result);
            c0 = 1'b1; a = 4'hf; b = 4'h0; #STEP;
            check_result("L283-010", 5'd16, result);
            c0 = 1'b0; a = 4'hf; b = 4'hf; #STEP;
            check_result("L283-010", 5'd30, result);
            c0 = 1'b1; a = 4'hf; b = 4'hf; #STEP;
            check_result("L283-010", 5'd31, result);
        end
    endtask

    task t_exhaustive;
        integer vector;
        reg [8:0] inputs;
        reg [4:0] expected;
        begin
            exhaustive_vectors = 0;
            for (vector = 0; vector < 512; vector = vector + 1) begin
                inputs = vector;
                set_inputs(inputs);
                #STEP;
                expected = inputs[7:4] + inputs[3:0] + inputs[8];
                check_result("L283-011", expected, result);
                exhaustive_vectors = exhaustive_vectors + 1;
            end
            $display("[INFO] L283-011 exhaustive vectors passed: %0d/512",
                     exhaustive_vectors - (errors - errors_start));
            $fdisplay(logfd,
                      "[INFO] L283-011 exhaustive vectors passed: %0d/512",
                      exhaustive_vectors - (errors - errors_start));
        end
    endtask

    task t_unknown_inputs;
        integer unknown_kind;
        begin
            a = 4'b0000;
            b = 4'b0000;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                if (unknown_kind == 0) c0 = 1'bx;
                else c0 = 1'bz;
                #STEP;
                check_result("L283-020", 5'bxxxxx, result);

                c0 = 1'b0;
                a = 4'b0000;
                b = 4'b0000;
                if (unknown_kind == 0) a[0] = 1'bx;
                else a[0] = 1'bz;
                #STEP;
                check_result("L283-020", 5'bxxxxx, result);

                a = 4'b0000;
                b = 4'b0000;
                if (unknown_kind == 0) b[3] = 1'bx;
                else b[3] = 1'bz;
                #STEP;
                check_result("L283-020", 5'bxxxxx, result);
            end
        end
    endtask

    task t_zero_delay;
        begin
            c0 = 1'b0; a = 4'h0; b = 4'h0; #0.001;
            check_result("L283-030", 5'd0, result);
            c0 = 1'b1; a = 4'hf; b = 4'h0; #0.001;
            check_result("L283-030", 5'd16, result);
            c0 = 1'b1; a = 4'ha; b = 4'h5; #0.001;
            check_result("L283-030", 5'd16, result);
        end
    endtask

    task timed_c0_transition;
        input [8*8-1:0] id;
        input [4:0] before_result;
        input [4:0] after_result;
        input integer sum_delay;
        input integer carry_delay;
        begin
            if (sum_delay <= carry_delay) begin
                #(sum_delay - EPS);
                check_timed_result(id, before_result, t_result);
                #(2 * EPS);
                check_timed_result(id,
                                   (sum_delay == carry_delay) ? after_result :
                                   {before_result[4], after_result[3:0]},
                                   t_result);
                if (carry_delay > sum_delay) begin
                    #(carry_delay - sum_delay - 2 * EPS);
                    check_timed_result(id,
                                       {before_result[4], after_result[3:0]},
                                       t_result);
                    #(2 * EPS);
                    check_timed_result(id, after_result, t_result);
                end
            end else begin
                #(carry_delay - EPS);
                check_timed_result(id, before_result, t_result);
                #(2 * EPS);
                check_timed_result(id,
                                   (carry_delay == sum_delay) ? after_result :
                                   {after_result[4], before_result[3:0]},
                                   t_result);
                if (sum_delay > carry_delay) begin
                    #(sum_delay - carry_delay - 2 * EPS);
                    check_timed_result(id,
                                       {after_result[4], before_result[3:0]},
                                       t_result);
                    #(2 * EPS);
                    check_timed_result(id, after_result, t_result);
                end
            end
        end
    endtask

    task t_c0_timing;
        begin
            t_a = 4'b1111;
            t_b = 4'b0000;
            t_c0 = 1'b0;
            #(SETTLE);
            check_timed_result("L283-040", 5'b01111, t_result);

            t_c0 = 1'b1;
            timed_c0_transition("L283-040", 5'b01111, 5'b10000,
                                T_C0_S_PHL, T_C0_C4_PLH);

            #(SETTLE);
            t_c0 = 1'b0;
            timed_c0_transition("L283-040", 5'b10000, 5'b01111,
                                T_C0_S_PLH, T_C0_C4_PHL);
        end
    endtask

    task t_ab_timing;
        begin
            t_c0 = 1'b0;
            t_a = 4'b0000;
            t_b = 4'b0000;
            #(SETTLE);
            check_timed_result("L283-041", 5'b00000, t_result);
            t_a[0] = 1'b1;
            #(T_AB_S_PLH - EPS);
            check_timed_result("L283-041", 5'b00000, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b00001, t_result);

            #(SETTLE);
            t_a = 4'b1110;
            t_b = 4'b0001;
            #(SETTLE);
            check_timed_result("L283-041", 5'b01111, t_result);
            t_a[0] = 1'b1;
            #(T_AB_C4_PLH - EPS);
            check_timed_result("L283-041", 5'b01111, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b11111, t_result);
            #(T_AB_S_PHL - T_AB_C4_PLH - 2 * EPS);
            check_timed_result("L283-041", 5'b11111, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b10000, t_result);

            #(SETTLE);
            t_a[0] = 1'b0;
            #(T_AB_C4_PHL - EPS);
            check_timed_result("L283-041", 5'b10000, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b00000, t_result);
            #(T_AB_S_PLH - T_AB_C4_PHL - 2 * EPS);
            check_timed_result("L283-041", 5'b00000, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b01111, t_result);

            #(SETTLE);
            t_a = 4'b0001;
            t_b = 4'b0000;
            #(SETTLE);
            check_timed_result("L283-041", 5'b00001, t_result);
            t_a[0] = 1'b0;
            #(T_AB_S_PHL - EPS);
            check_timed_result("L283-041", 5'b00001, t_result);
            #(2 * EPS);
            check_timed_result("L283-041", 5'b00000, t_result);
        end
    endtask

    task t_weighted_bits;
        integer bit_index;
        reg [3:0] one_hot;
        begin
            c0 = 1'b0;
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                one_hot = 4'b0001 << bit_index;
                a = one_hot;
                b = 4'b0000;
                #STEP;
                check_result("L283-050", {1'b0, one_hot}, result);
                a = 4'b0000;
                b = one_hot;
                #STEP;
                check_result("L283-050", {1'b0, one_hot}, result);
            end
        end
    endtask

    task t_carry_propagation;
        begin
            c0 = 1'b0; a = 4'b1111; b = 4'b0001; #STEP;
            check_result("L283-051", 5'b10000, result);
            c0 = 1'b1; a = 4'b0101; b = 4'b1010; #STEP;
            check_result("L283-051", 5'b10000, result);
            c0 = 1'b0; a = 4'b1010; b = 4'b0101; #STEP;
            check_result("L283-051", 5'b01111, result);
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls283_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls283_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS283: MAX_TIMING=%0d", MAX_TIMING);

        checks = 0;
        errors = 0;
        exhaustive_vectors = 0;
        c0 = 1'b0;
        a = 4'b0000;
        b = 4'b0000;
        t_c0 = 1'b0;
        t_a = 4'b0000;
        t_b = 4'b0000;
        #STEP;

        begin_test("L283-010"); t_boundary_cases; end_test("L283-010");
        begin_test("L283-011"); t_exhaustive; end_test("L283-011");
        begin_test("L283-020"); t_unknown_inputs; end_test("L283-020");
        begin_test("L283-030"); t_zero_delay; end_test("L283-030");
        begin_test("L283-040"); t_c0_timing; end_test("L283-040");
        begin_test("L283-041"); t_ab_timing; end_test("L283-041");
        begin_test("L283-050"); t_weighted_bits; end_test("L283-050");
        begin_test("L283-051"); t_carry_propagation; end_test("L283-051");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS283: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS283: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS283: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS283: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS283: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS283: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls283.vcd");
        $dumpvars(0, tb_sn74ls283);
    end
`endif

endmodule

`default_nettype wire
