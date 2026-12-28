// Self-checking testbench for cy62256ll_70pc; implements M62256-xxx test-plan IDs.
//
// Typical run:
//   vsim -c work.tb_cy62256ll_70pc -do "run -all; quit -f"
// Maximum timing run:
//   vsim -c work.tb_cy62256ll_70pc -GMAX_TIMING=1 -do "run -all; quit -f"
// Results are written to sim\logs\tb_cy62256ll_70pc_typ.log or _max.log.

`timescale 1ns/1ps
`default_nettype none

module tb_cy62256ll_70pc;

    parameter MAX_TIMING = 0;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 1000000;

    localparam T_AA = 70;
    localparam T_ACE = 70;
    localparam T_DOE = 35;
    localparam T_HZOE = 25;
    localparam T_HZCE = 25;
    localparam T_LZWE = 5;
    localparam T_HZWE = 25;
    localparam T_SCE = 60;
    localparam T_AW = 60;
    localparam T_PWE = 50;
    localparam T_HD = 0;
    localparam STEP = 1;
    localparam real EPS = 0.1;

    reg [14:0] addr;
    reg cs_n, oe_n, we_n;
    reg [7:0] data_drive;
    reg drive_data;
    tri [7:0] data_bus;

    reg [14:0] t_addr;
    reg t_cs_n, t_oe_n, t_we_n;
    reg [7:0] t_data_drive;
    reg t_drive_data;
    tri [7:0] t_data_bus;

    integer checks, errors;
    integer checks_start, errors_start;
    integer logfd;

    assign data_bus = drive_data ? data_drive : 8'bzzzz_zzzz;
    assign t_data_bus = t_drive_data ? t_data_drive : 8'bzzzz_zzzz;

    cy62256ll_70pc dut (
        .a1(addr[0]), .a2(addr[1]), .a3(addr[2]), .a4(addr[3]), .a5(addr[4]),
        .a6(addr[5]), .a7(addr[6]), .a8(addr[7]), .a9(addr[8]), .a10(addr[9]),
        .a11(addr[10]), .a12(addr[11]), .a13(addr[12]), .a14(addr[13]), .a15(addr[14]),
        .q1(data_bus[0]), .q2(data_bus[1]), .q3(data_bus[2]), .q4(data_bus[3]),
        .q5(data_bus[4]), .q6(data_bus[5]), .q7(data_bus[6]), .q8(data_bus[7]),
        .cs_n(cs_n), .oe_n(oe_n), .we_n(we_n)
    );

    cy62256ll_70pc #(
        .T_RC(70), .T_AA(T_AA), .T_OHA(5), .T_ACE(T_ACE), .T_DOE(T_DOE),
        .T_LZOE(5), .T_HZOE(T_HZOE), .T_LZCE(5), .T_HZCE(T_HZCE),
        .T_PU(0), .T_PD(70),
        .T_WC(70), .T_SCE(60), .T_AW(60), .T_HA(0), .T_SA(0),
        .T_PWE(50), .T_SD(30), .T_HD(0), .T_HZWE(T_HZWE), .T_LZWE(T_LZWE)
    ) dut_timing (
        .a1(t_addr[0]), .a2(t_addr[1]), .a3(t_addr[2]), .a4(t_addr[3]),
        .a5(t_addr[4]), .a6(t_addr[5]), .a7(t_addr[6]), .a8(t_addr[7]),
        .a9(t_addr[8]), .a10(t_addr[9]), .a11(t_addr[10]), .a12(t_addr[11]),
        .a13(t_addr[12]), .a14(t_addr[13]), .a15(t_addr[14]),
        .q1(t_data_bus[0]), .q2(t_data_bus[1]), .q3(t_data_bus[2]), .q4(t_data_bus[3]),
        .q5(t_data_bus[4]), .q6(t_data_bus[5]), .q7(t_data_bus[6]), .q8(t_data_bus[7]),
        .cs_n(t_cs_n), .oe_n(t_oe_n), .we_n(t_we_n)
    );

    task check_bus;
        input [8*16-1:0] id;
        input [7:0] expected;
        input [7:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected data=%b actual=%b addr=%h @%0t",
                         id, expected, actual, addr, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected data=%b actual=%b addr=%h @%0t",
                          id, expected, actual, addr, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: data=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: data=%b @%0t", id, actual, $time);
            end
        end
    endtask

    task check_timed_bus;
        input [8*16-1:0] id;
        input [7:0] expected;
        input [7:0] actual;
        begin
            checks = checks + 1;
            if (actual !== expected) begin
                errors = errors + 1;
                $display("[FAIL] %0s: expected timed data=%b actual=%b @%0t",
                         id, expected, actual, $time);
                $fdisplay(logfd,
                          "[FAIL] %0s: expected timed data=%b actual=%b @%0t",
                          id, expected, actual, $time);
            end else if (VERBOSE) begin
                $display("[ ok ] %0s: timed data=%b @%0t", id, actual, $time);
                $fdisplay(logfd, "[ ok ] %0s: timed data=%b @%0t",
                          id, actual, $time);
            end
        end
    endtask

    task begin_test;
        input [8*16-1:0] id;
        begin
            checks_start = checks;
            errors_start = errors;
        end
    endtask

    task end_test;
        input [8*16-1:0] id;
        begin
            $display("[%0s] %0s: %0d checks, %0d errors",
                     (errors == errors_start) ? "PASS" : "FAIL",
                     id, checks - checks_start, errors - errors_start);
            $fdisplay(logfd, "[%0s] %0s: %0d checks, %0d errors",
                      (errors == errors_start) ? "PASS" : "FAIL",
                      id, checks - checks_start, errors - errors_start);
        end
    endtask

    task write_we;
        input [14:0] write_addr;
        input [7:0] write_data;
        input integer pulse_width;
        begin
            addr = write_addr;
            data_drive = write_data;
            drive_data = 1'b1;
            cs_n = 1'b0;
            oe_n = 1'b1;
            we_n = 1'b1;
            #STEP;
            we_n = 1'b0;
            #(pulse_width);
            we_n = 1'b1;
            #STEP;
            drive_data = 1'b0;
        end
    endtask

    task write_cs;
        input [14:0] write_addr;
        input [7:0] write_data;
        input integer pulse_width;
        begin
            addr = write_addr;
            data_drive = write_data;
            drive_data = 1'b1;
            cs_n = 1'b1;
            oe_n = 1'b1;
            we_n = 1'b0;
            #STEP;
            cs_n = 1'b0;
            #(pulse_width);
            cs_n = 1'b1;
            #STEP;
            we_n = 1'b1;
            drive_data = 1'b0;
        end
    endtask

    task read_at;
        input [14:0] read_addr;
        input [7:0] expected;
        input [8*16-1:0] id;
        begin
            drive_data = 1'b0;
            addr = read_addr;
            we_n = 1'b1;
            cs_n = 1'b0;
            oe_n = 1'b0;
            #STEP;
            check_bus(id, expected, data_bus);
        end
    endtask

    task t_boundary_addresses;
        begin
            write_we(15'h0000, 8'ha5, 1);
            write_we(15'h4000, 8'h5a, 1);
            write_we(15'h7fff, 8'hff, 1);
            read_at(15'h0000, 8'ha5, "M62256-010");
            read_at(15'h4000, 8'h5a, "M62256-010");
            read_at(15'h7fff, 8'hff, "M62256-010");
        end
    endtask

    task t_pattern_readback;
        integer index;
        reg [7:0] patterns [0:5];
        begin
            patterns[0] = 8'h00;
            patterns[1] = 8'hff;
            patterns[2] = 8'haa;
            patterns[3] = 8'h55;
            patterns[4] = 8'h01;
            patterns[5] = 8'h80;
            for (index = 0; index < 6; index = index + 1)
                write_we(15'h0010 + index, patterns[index], 1);
            for (index = 0; index < 6; index = index + 1)
                read_at(15'h0010 + index, patterns[index], "M62256-011");
        end
    endtask

    task t_write_modes;
        begin
            write_we(15'h0120, 8'h96, 55);
            read_at(15'h0120, 8'h96, "M62256-012");
            write_cs(15'h0121, 8'h69, 65);
            read_at(15'h0121, 8'h69, "M62256-012");
        end
    endtask

    task t_hiz_and_unknown_address;
        begin
            write_we(15'h0042, 8'h5a, 1);
            drive_data = 1'b0;
            cs_n = 1'b1;
            oe_n = 1'b0;
            we_n = 1'b1;
            #STEP;
            check_bus("M62256-020", 8'bzzzz_zzzz, data_bus);

            cs_n = 1'b0;
            oe_n = 1'b1;
            #STEP;
            check_bus("M62256-020", 8'bzzzz_zzzz, data_bus);

            oe_n = 1'b0;
            addr = 15'h0042;
            #STEP;
            check_bus("M62256-020", 8'h5a, data_bus);
            addr[0] = 1'bx;
            #STEP;
            check_bus("M62256-020", 8'hxx, data_bus);
            addr[0] = 1'bz;
            #STEP;
            check_bus("M62256-020", 8'hxx, data_bus);
        end
    endtask

    task t_zero_delay;
        begin
            cs_n = 1'b1;
            oe_n = 1'b1;
            we_n = 1'b1;
            drive_data = 1'b0;
            addr = 15'h1234;
            data_drive = 8'h3c;
            drive_data = 1'b1;
            cs_n = 1'b0;
            we_n = 1'b0;
            #STEP;
            we_n = 1'b1;
            #STEP;
            drive_data = 1'b0;
            #0.001;
            check_bus("M62256-030", 8'bzzzz_zzzz, data_bus);
            oe_n = 1'b0;
            #0.001;
            check_bus("M62256-030", 8'h3c, data_bus);
        end
    endtask

    task write_timed;
        input [14:0] write_addr;
        input [7:0] write_data;
        begin
            t_drive_data = 1'b0;
            t_cs_n = 1'b1;
            t_oe_n = 1'b1;
            t_we_n = 1'b1;
            #(T_HZCE + 1);
            t_addr = write_addr;
            t_data_drive = write_data;
            t_drive_data = 1'b1;
            t_cs_n = 1'b0;
            #(T_SCE);
            t_we_n = 1'b0;
            #(T_PWE);
            t_we_n = 1'b1;
            #(T_HD + 1);
            t_drive_data = 1'b0;
            t_cs_n = 1'b1;
            #(T_HZCE + 1);
        end
    endtask

    task t_read_timing;
        begin
            write_timed(15'h0000, 8'h00);
            write_timed(15'h0001, 8'hff);
            t_addr = 15'h0000;
            t_cs_n = 1'b0;
            t_oe_n = 1'b0;
            t_we_n = 1'b1;
            #(T_AA + 1);
            check_timed_bus("M62256-040", 8'h00, t_data_bus);
            t_addr = 15'h0001;
            #(T_AA - EPS);
            check_timed_bus("M62256-040", 8'h00, t_data_bus);
            #(2 * EPS);
            check_timed_bus("M62256-040", 8'hff, t_data_bus);

            t_cs_n = 1'b1;
            #(T_HZCE + 1);
            check_timed_bus("M62256-040", 8'bzzzz_zzzz, t_data_bus);
            t_cs_n = 1'b0;
            #(T_ACE - EPS);
            check_timed_bus("M62256-040", 8'bzzzz_zzzz, t_data_bus);
            #(2 * EPS);
            check_timed_bus("M62256-040", 8'hff, t_data_bus);

            t_oe_n = 1'b1;
            #(T_HZOE + 1);
            check_timed_bus("M62256-040", 8'bzzzz_zzzz, t_data_bus);
            t_oe_n = 1'b0;
            #(T_DOE - EPS);
            check_timed_bus("M62256-040", 8'bzzzz_zzzz, t_data_bus);
            #(2 * EPS);
            check_timed_bus("M62256-040", 8'hff, t_data_bus);

            t_oe_n = 1'b1;
            #(T_HZOE - EPS);
            check_timed_bus("M62256-040", 8'hff, t_data_bus);
            #(2 * EPS);
            check_timed_bus("M62256-040", 8'bzzzz_zzzz, t_data_bus);
        end
    endtask

    task t_write_timing;
        begin
            write_timed(15'h0321, 8'ha6);
            t_addr = 15'h0321;
            t_cs_n = 1'b0;
            t_oe_n = 1'b0;
            t_we_n = 1'b1;
            #(T_AA + 1);
            check_timed_bus("M62256-041", 8'ha6, t_data_bus);

            t_we_n = 1'b0;
            #(T_HZWE + EPS);
            check_timed_bus("M62256-041", 8'bzzzz_zzzz, t_data_bus);

            t_data_drive = 8'ha6;
            t_drive_data = 1'b1;
            #STEP;
            t_we_n = 1'b1;
            t_drive_data = 1'b0;
            #(T_LZWE - EPS);
            check_timed_bus("M62256-041", 8'bzzzz_zzzz, t_data_bus);
            #(2 * EPS);
            check_timed_bus("M62256-041", 8'ha6, t_data_bus);
        end
    endtask

    task t_one_hot_addresses;
        integer bit_index;
        reg [14:0] one_hot;
        reg [7:0] pattern;
        begin
            for (bit_index = 0; bit_index < 15; bit_index = bit_index + 1) begin
                one_hot = 15'h0001 << bit_index;
                pattern = bit_index + 1;
                write_we(one_hot, pattern, 1);
            end
            for (bit_index = 0; bit_index < 15; bit_index = bit_index + 1) begin
                one_hot = 15'h0001 << bit_index;
                pattern = bit_index + 1;
                read_at(one_hot, pattern, "M62256-050");
            end
        end
    endtask

    initial begin
        if (MAX_TIMING)
            logfd = $fopen("sim\\logs\\tb_cy62256ll_70pc_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_cy62256ll_70pc_typ.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd,
                  "TB_CY62256LL_70PC: MAX_TIMING=%0d; timing checks use datasheet limits",
                  MAX_TIMING);

        checks = 0;
        errors = 0;
        addr = 15'h0000;
        cs_n = 1'b1;
        oe_n = 1'b1;
        we_n = 1'b1;
        data_drive = 8'h00;
        drive_data = 1'b0;
        t_addr = 15'h0000;
        t_cs_n = 1'b1;
        t_oe_n = 1'b1;
        t_we_n = 1'b1;
        t_data_drive = 8'h00;
        t_drive_data = 1'b0;
        #STEP;

        begin_test("M62256-010"); t_boundary_addresses; end_test("M62256-010");
        begin_test("M62256-011"); t_pattern_readback; end_test("M62256-011");
        begin_test("M62256-012"); t_write_modes; end_test("M62256-012");
        begin_test("M62256-020"); t_hiz_and_unknown_address; end_test("M62256-020");
        begin_test("M62256-030"); t_zero_delay; end_test("M62256-030");
        begin_test("M62256-040"); t_read_timing; end_test("M62256-040");
        begin_test("M62256-041"); t_write_timing; end_test("M62256-041");
        begin_test("M62256-050"); t_one_hot_addresses; end_test("M62256-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_CY62256LL_70PC: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_CY62256LL_70PC: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_CY62256LL_70PC: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_CY62256LL_70PC: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_CY62256LL_70PC: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_CY62256LL_70PC: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_cy62256ll_70pc.vcd");
        $dumpvars(0, tb_cy62256ll_70pc);
    end
`endif

endmodule

`default_nettype wire
