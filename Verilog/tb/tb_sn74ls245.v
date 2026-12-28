// Self-checking testbench for sn74ls245; implements test-plan IDs L245-xxx.
//
// Typical run:
//   vsim -c work.tb_sn74ls245 -do "run -all; quit -f"
// Maximum run:
//   vsim -c work.tb_sn74ls245 -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_sn74ls245_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls245;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam T_PLH = MAX_TIMING ? 12 : 8;
    localparam T_PHL = MAX_TIMING ? 12 : 8;
    localparam T_PLZ = MAX_TIMING ? 25 : 15;
    localparam T_PZH = MAX_TIMING ? 40 : 25;
    localparam T_PHZ = MAX_TIMING ? 28 : 15;
    localparam T_PZL = MAX_TIMING ? 40 : 27;
    localparam SETTLE = 50;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg dir, ce_n;
    reg [7:0] a_drive, b_drive;
    reg drive_a, drive_b;
    tri [7:0] a_bus, b_bus;

    reg t_dir, t_ce_n;
    reg [7:0] t_a_drive, t_b_drive;
    reg t_drive_a, t_drive_b;
    tri [7:0] t_a_bus, t_b_bus;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    assign a_bus = drive_a ? a_drive : 8'bzzzz_zzzz;
    assign b_bus = drive_b ? b_drive : 8'bzzzz_zzzz;
    assign t_a_bus = t_drive_a ? t_a_drive : 8'bzzzz_zzzz;
    assign t_b_bus = t_drive_b ? t_b_drive : 8'bzzzz_zzzz;

    sn74ls245 dut (
        .a1(a_bus[0]), .a2(a_bus[1]), .a3(a_bus[2]), .a4(a_bus[3]),
        .a5(a_bus[4]), .a6(a_bus[5]), .a7(a_bus[6]), .a8(a_bus[7]),
        .b1(b_bus[0]), .b2(b_bus[1]), .b3(b_bus[2]), .b4(b_bus[3]),
        .b5(b_bus[4]), .b6(b_bus[5]), .b7(b_bus[6]), .b8(b_bus[7]),
        .dir(dir), .ce_n(ce_n)
    );

    sn74ls245 #(
        .T_PLH(T_PLH), .T_PHL(T_PHL),
        .T_PLZ(T_PLZ), .T_PZH(T_PZH), .T_PHZ(T_PHZ), .T_PZL(T_PZL)
    ) dut_timing (
        .a1(t_a_bus[0]), .a2(t_a_bus[1]), .a3(t_a_bus[2]), .a4(t_a_bus[3]),
        .a5(t_a_bus[4]), .a6(t_a_bus[5]), .a7(t_a_bus[6]), .a8(t_a_bus[7]),
        .b1(t_b_bus[0]), .b2(t_b_bus[1]), .b3(t_b_bus[2]), .b4(t_b_bus[3]),
        .b5(t_b_bus[4]), .b6(t_b_bus[5]), .b7(t_b_bus[6]), .b8(t_b_bus[7]),
        .dir(t_dir), .ce_n(t_ce_n)
    );

    task check_bus;
        input [8*8-1:0] id;
        input [7:0] expected;
        input [7:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected=%b actual=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd, "[FAIL] %0s: expected=%b actual=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: bus=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: bus=%b @%0t", id, actual, $time);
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

    task t_a_to_b;
        integer sample_index;
        reg [7:0] samples [0:5];
        begin
            samples[0] = 8'h00;
            samples[1] = 8'hff;
            samples[2] = 8'haa;
            samples[3] = 8'h55;
            samples[4] = 8'h01;
            samples[5] = 8'h80;
            ce_n = 1'b0;
            dir = 1'b1;
            drive_a = 1'b1;
            drive_b = 1'b0;
            for (sample_index = 0; sample_index < 6; sample_index = sample_index + 1) begin
                a_drive = samples[sample_index];
                #STEP;
                check_bus("L245-010", samples[sample_index], b_bus);
            end
        end
    endtask

    task t_b_to_a;
        integer sample_index;
        reg [7:0] samples [0:5];
        begin
            samples[0] = 8'h00;
            samples[1] = 8'hff;
            samples[2] = 8'haa;
            samples[3] = 8'h55;
            samples[4] = 8'h01;
            samples[5] = 8'h80;
            ce_n = 1'b0;
            dir = 1'b0;
            drive_a = 1'b0;
            drive_b = 1'b1;
            for (sample_index = 0; sample_index < 6; sample_index = sample_index + 1) begin
                b_drive = samples[sample_index];
                #STEP;
                check_bus("L245-011", samples[sample_index], a_bus);
            end
        end
    endtask

    task t_isolation;
        integer direction;
        begin
            ce_n = 1'b1;
            drive_a = 1'b0;
            drive_b = 1'b0;
            for (direction = 0; direction < 2; direction = direction + 1) begin
                dir = direction[0];
                #STEP;
                check_bus("L245-012", 8'bzzzz_zzzz, a_bus);
                check_bus("L245-012", 8'bzzzz_zzzz, b_bus);

                drive_a = 1'b1;
                a_drive = 8'haa;
                #STEP;
                check_bus("L245-012", 8'haa, a_bus);
                check_bus("L245-012", 8'bzzzz_zzzz, b_bus);
                drive_a = 1'b0;
                #STEP;
                check_bus("L245-012", 8'bzzzz_zzzz, a_bus);
                check_bus("L245-012", 8'bzzzz_zzzz, b_bus);

                drive_b = 1'b1;
                b_drive = 8'h55;
                #STEP;
                check_bus("L245-012", 8'bzzzz_zzzz, a_bus);
                check_bus("L245-012", 8'h55, b_bus);
                drive_b = 1'b0;
                #STEP;
                check_bus("L245-012", 8'bzzzz_zzzz, a_bus);
                check_bus("L245-012", 8'bzzzz_zzzz, b_bus);
            end
        end
    endtask

    task t_unknown_data;
        integer unknown_kind;
        integer bit_index;
        reg [7:0] expected;
        begin
            ce_n = 1'b0;
            dir = 1'b1;
            drive_a = 1'b1;
            drive_b = 1'b0;
            for (unknown_kind = 0; unknown_kind < 2; unknown_kind = unknown_kind + 1) begin
                for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                    a_drive = 8'h00;
                    if (unknown_kind == 0) begin
                        a_drive[bit_index] = 1'bx;
                        expected = 8'h00;
                        expected[bit_index] = 1'bx;
                    end else begin
                        a_drive[bit_index] = 1'bz;
                        expected = 8'h00;
                        expected[bit_index] = 1'bx;
                    end
                    #STEP;
                    check_bus("L245-020", expected, b_bus);
                end
            end

            ce_n = 1'b1;
            drive_a = 1'b0;
            drive_b = 1'b0;
            dir = 1'bx;
            #STEP;
            check_bus("L245-020", 8'bzzzz_zzzz, a_bus);
            check_bus("L245-020", 8'bzzzz_zzzz, b_bus);
            dir = 1'bz;
            #STEP;
            check_bus("L245-020", 8'bzzzz_zzzz, a_bus);
            check_bus("L245-020", 8'bzzzz_zzzz, b_bus);
        end
    endtask

    task t_zero_delay;
        begin
            drive_a = 1'b1;
            drive_b = 1'b0;
            a_drive = 8'haa;
            dir = 1'b1;
            ce_n = 1'b0;
            #0.001;
            check_bus("L245-030", 8'haa, b_bus);
            ce_n = 1'b1;
            #0.001;
            check_bus("L245-030", 8'bzzzz_zzzz, b_bus);
            drive_a = 1'b0;
            drive_b = 1'b1;
            b_drive = 8'h55;
            dir = 1'b0;
            ce_n = 1'b0;
            #0.001;
            check_bus("L245-030", 8'h55, a_bus);
        end
    endtask

    task timed_data_transition;
        input [8*8-1:0] id;
        input [7:0] expected_before;
        input [7:0] expected_after;
        input integer output_b;
        input integer delay_value;
        begin
            #(delay_value - EPS);
            if (output_b)
                check_bus(id, expected_before, t_b_bus);
            else
                check_bus(id, expected_before, t_a_bus);
            #(2 * EPS);
            if (output_b)
                check_bus(id, expected_after, t_b_bus);
            else
                check_bus(id, expected_after, t_a_bus);
        end
    endtask

    task t_data_timing;
        begin
            t_drive_a = 1'b1;
            t_drive_b = 1'b0;
            t_a_drive = 8'h00;
            t_dir = 1'b1;
            t_ce_n = 1'b0;
            #(SETTLE);
            t_a_drive = 8'hff;
            timed_data_transition("L245-040", 8'h00, 8'hff, 1, T_PLH);
            #(SETTLE);
            t_a_drive = 8'h00;
            timed_data_transition("L245-040", 8'hff, 8'h00, 1, T_PHL);
            t_ce_n = 1'b1;
            #(T_PHZ + 1);

            t_drive_a = 1'b0;
            t_drive_b = 1'b1;
            t_b_drive = 8'h00;
            t_dir = 1'b0;
            t_ce_n = 1'b0;
            #(SETTLE);
            t_b_drive = 8'hff;
            timed_data_transition("L245-040", 8'h00, 8'hff, 0, T_PLH);
            #(SETTLE);
            t_b_drive = 8'h00;
            timed_data_transition("L245-040", 8'hff, 8'h00, 0, T_PHL);
            t_ce_n = 1'b1;
            #(T_PHZ + 1);
        end
    endtask

    task t_enable_disable_timing;
        reg [7:0] partial_disable;
        begin
            t_dir = 1'b1;
            t_ce_n = 1'b1;
            t_drive_a = 1'b1;
            t_drive_b = 1'b0;
            t_a_drive = 8'haa;
            #(SETTLE);
            check_bus("L245-041", 8'bzzzz_zzzz, t_b_bus);

            t_ce_n = 1'b0;
            #(T_PZH - EPS);
            check_bus("L245-041", 8'bzzzz_zzzz, t_b_bus);
            #(2 * EPS);
            if (T_PZH < T_PZL)
                check_bus("L245-041", 8'b1z1z_1z1z, t_b_bus);
            else
                check_bus("L245-041", 8'haa, t_b_bus);
            if (T_PZL > T_PZH) begin
                #(T_PZL - T_PZH - 2 * EPS);
                check_bus("L245-041", 8'b1z1z_1z1z, t_b_bus);
                #(2 * EPS);
                check_bus("L245-041", 8'haa, t_b_bus);
            end

            t_ce_n = 1'b1;
            if (T_PHZ < T_PLZ)
                partial_disable = 8'bz0z0_z0z0;
            else if (T_PLZ < T_PHZ)
                partial_disable = 8'b1z1z_1z1z;
            else
                partial_disable = 8'bzzzz_zzzz;

            if (T_PHZ <= T_PLZ) begin
                #(T_PHZ - EPS);
                check_bus("L245-041", 8'haa, t_b_bus);
                #(2 * EPS);
                check_bus("L245-041", partial_disable, t_b_bus);
                if (T_PLZ > T_PHZ) begin
                    #(T_PLZ - T_PHZ - 2 * EPS);
                    check_bus("L245-041", partial_disable, t_b_bus);
                    #(2 * EPS);
                    check_bus("L245-041", 8'bzzzz_zzzz, t_b_bus);
                end
            end else begin
                #(T_PLZ - EPS);
                check_bus("L245-041", 8'haa, t_b_bus);
                #(2 * EPS);
                check_bus("L245-041", partial_disable, t_b_bus);
                #(T_PHZ - T_PLZ - 2 * EPS);
                check_bus("L245-041", partial_disable, t_b_bus);
                #(2 * EPS);
                check_bus("L245-041", 8'bzzzz_zzzz, t_b_bus);
            end
        end
    endtask

    task t_bit_order;
        integer bit_index;
        reg [7:0] pattern;
        begin
            ce_n = 1'b0;
            dir = 1'b1;
            drive_a = 1'b1;
            drive_b = 1'b0;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                pattern = 8'h01 << bit_index;
                a_drive = pattern;
                #STEP;
                check_bus("L245-050", pattern, b_bus);
            end

            dir = 1'b0;
            drive_a = 1'b0;
            drive_b = 1'b1;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                pattern = 8'h01 << bit_index;
                b_drive = pattern;
                #STEP;
                check_bus("L245-050", pattern, a_bus);
            end
        end
    endtask

    task t_bus_contention;
        begin
            dir = 1'b1;
            ce_n = 1'b0;
            drive_a = 1'b1;
            drive_b = 1'b1;
            a_drive = 8'h00;
            b_drive = 8'hff;
            #STEP;
            check_bus("L245-051", 8'bxxxxxxxx, b_bus);
            drive_b = 1'b0;
            #STEP;
            check_bus("L245-051", 8'h00, b_bus);
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_sn74ls245_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls245_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS245: MAX_TIMING=%0d", MAX_TIMING);

        checks = 0;
        errors = 0;
        dir = 1'b0;
        ce_n = 1'b1;
        a_drive = 8'h00;
        b_drive = 8'h00;
        drive_a = 1'b0;
        drive_b = 1'b0;
        t_dir = 1'b0;
        t_ce_n = 1'b1;
        t_a_drive = 8'h00;
        t_b_drive = 8'h00;
        t_drive_a = 1'b0;
        t_drive_b = 1'b0;
        #STEP;

        begin_test("L245-010"); t_a_to_b; end_test("L245-010");
        begin_test("L245-011"); t_b_to_a; end_test("L245-011");
        begin_test("L245-012"); t_isolation; end_test("L245-012");
        begin_test("L245-020"); t_unknown_data; end_test("L245-020");
        begin_test("L245-030"); t_zero_delay; end_test("L245-030");
        begin_test("L245-040"); t_data_timing; end_test("L245-040");
        begin_test("L245-041"); t_enable_disable_timing; end_test("L245-041");
        begin_test("L245-050"); t_bit_order; end_test("L245-050");
        begin_test("L245-051"); t_bus_contention; end_test("L245-051");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS245: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS245: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS245: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS245: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS245: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS245: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls245.vcd");
        $dumpvars(0, tb_sn74ls245);
    end
`endif

endmodule

`default_nettype wire
