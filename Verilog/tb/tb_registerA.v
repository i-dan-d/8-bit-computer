`timescale 1ns/1ps
`default_nettype none
`include "../rtl/timing_cfg.vh"
module tb_registerA;
    tri [7:0] bus;
    reg [7:0] drive_bus;
    reg drive_enable;
    reg clk, clr, ao_n, ai_n;
    wire [7:0] a;

    parameter TIMEOUT = 500000; //500000 ns
    parameter VERBOSE = 0;     //1 = prints all correct tests

`ifdef TIMING_TYP
    localparam STEP = 40;
`elsif TIMING_MAX
    localparam STEP = 40;
`else
    localparam STEP = 1;
`endif
    
    integer checks, errors, checks_start, errors_start;

    assign bus = (ao_n===1'b1 && drive_enable===1'b1) ? drive_bus : 8'bzzzz_zzzz;

    registerA dut(
        .bus1(bus[0]), .bus2(bus[1]), .bus3(bus[2]), .bus4(bus[3]), 
        .bus5(bus[4]), .bus6(bus[5]), .bus7(bus[6]), .bus8(bus[7]),
        .a1(a[0]), .a2(a[1]), .a3(a[2]), .a4(a[3]), 
        .a5(a[4]), .a6(a[5]), .a7(a[6]), .a8(a[7]),
        .clk(clk), .clr(clr), .ao_n(ao_n), .ai_n(ai_n)
    );

    
    task begin_test;
        input [8*8:1] id;
        begin
            checks_start = checks;
            errors_start = errors;
        end
    endtask
    task end_test;
        input [8*8:1] id;
        begin
            if(errors == errors_start) $display("| PASS | %0s | checks: %0d - %0d |",
                                                            id, checks_start+1, checks);
            else $display("| FAIL | %0s | errors: %0d - %0d |",
                                                            id, errors_start+1, errors);
        end
    endtask
    task load_data;
        input [8*8:1] id;
        input [7:0] drive;
        begin
            ao_n = 1'b1; drive_enable = 1'b1; ai_n=1'b0; clk=1'b0;
            drive_bus = drive; 
            #STEP;
            clk =1'b1;
            #STEP;
            ai_n = 1'b1;
            #STEP;

        end
    endtask
    task check_bus;
        input [8*8:1] id;
        input [7:0] exp;
        input [7:0] act;
        begin
            checks = checks + 1;
            if(exp !== act)begin
                errors = errors + 1;
                $display("| FAIL | %0s | check: %d | error: %d | exp: %b | act: %b | %tps |",
                                    id, checks, errors, exp, act, $time);
            end else if(VERBOSE)$display("| OK | %0s | check: %d | %tps |",
                                    id, checks, $time);
        end

    endtask
    task check_regA;
        input [8*8:1] id;
        input [7:0] exp;
        input [7:0] act;
        begin
            checks = checks + 1;
            if(exp !== act)begin
                errors = errors + 1;
                $display("| FAIL | %0s | check: %d | error: %d | exp: %b | act: %b | %tps |",
                                    id, checks, errors, exp, act, $time);
            end else if(VERBOSE)$display("| OK | %0s | check: %d | %tps |",
                                    id, checks, $time);
        end
    endtask

    task t_asynchronous_reset_startup_state;
        input [8*8:1] id;
        begin
            clr = 1'b0; #STEP;
            load_data(id, 8'hFF);
            check_regA(id, 8'hFF, a);
            ao_n = 1'b0; drive_enable = 1'b0; #STEP;
            check_bus(id, 8'hFF, bus);

            clk = 1'b0; clr = 1'b1; #STEP;
            check_regA(id, 8'b0000_0000, a);
            ao_n = 1'b0; drive_enable = 1'b0; #STEP;
            check_bus(id, 8'b0000_0000, bus);

            clr = 1'b0; #STEP;
            load_data(id, 8'hFF);
            check_regA(id, 8'hFF, a);
            ao_n = 1'b0; drive_enable = 1'b0; #STEP;
            check_bus(id, 8'hFF, bus);

            clr = 1'b1; clk = 1'b1; #STEP;
            check_regA(id, 8'b0000_0000, a);
            ao_n = 1'b0; drive_enable = 1'b0; #STEP;
            check_bus(id, 8'b0000_0000, bus);
            clr = 1'b0; clk = 1'b0; #STEP;
        end
    endtask

    task t_exhaustive_load;
        input [8*8:1] id;
        integer vec;
        begin
            clr = 1'b0; #STEP;
            clr = 1'b1; #STEP;
            clr = 1'b0; #STEP;
            for(vec=0; vec<256; vec = vec+1) begin
                ao_n = 1'b1; drive_enable = 1'b1;
                ai_n=1'b0; clk=1'b0;
                drive_bus = vec; #STEP;

                clk=1'b1; #STEP;

                check_regA(id, vec, a);

                ao_n = 1'b0; ai_n=1'b1; #STEP;

                check_bus(id, vec, bus);
                clk = 1'b0; #STEP;
            end
            vec = 256;
            $display("| PASS | %0s | %0d/256 |", id, (vec-(errors-errors_start)/2));

        end
    endtask
    task t_exhaustive_hold;
        input [8*8:1] id;
        integer vec;
        begin
            clr = 1'b0; #STEP;
            clr = 1'b1; #STEP;
            clr = 1'b0; #STEP;
            for(vec=0; vec<256; vec = vec+1) begin
                //LOAD 
                load_data(id, vec);
                //check HOLD
                ao_n = 1'b1; ai_n=1'b1;
                drive_enable = 1'b1;
                drive_bus=~(vec); clk=1'b0;
                #STEP;
                clk=1'b1;
                #STEP;
                check_regA(id, vec, a);
                ao_n = 1'b0; drive_enable = 1'b0;
                #STEP;
                check_bus(id, a, bus);
                ao_n = 1'b1; drive_enable = 1'b1;
                drive_bus=~(vec); clk=1'b0;
                #STEP;
                clk=1'b1;
                #STEP;
                check_regA(id, vec, a);
            end
            vec = 256;
            $display("| PASS | %0s | %0d/256 |", id, (vec-(errors-errors_start)/2));
        end
            
    endtask
    task t_pair_opposing_values;
        input [8*8:1] id;
        reg [7:0] column_first [0:3];
        reg [7:0] column_second [0:3];
        integer i;
        begin
        column_first[0] = 8'h00; column_second[0] = 8'hFF;
        column_first[1] = 8'hAA; column_second[1] = 8'h55;
        column_first[2] = 8'h01; column_second[2] = 8'hFE;
        column_first[3] = 8'h80; column_second[3] = 8'h7F;
            for(i = 0; i < 4; i = i + 1) begin
                //Load giá trị đầu.
                load_data(id, column_first[i]);
                check_regA(id, column_first[i], a);
                ao_n = 1'b0; drive_enable = 1'b0; #STEP;
                check_bus(id, column_first[i], bus);
                //Load giá trị đối lập.
                ao_n = 1'b1; drive_enable = 1'b1;
                load_data(id, column_second[i]);
                check_regA(id, column_second[i], a);
                check_regA(id, 8'hFF, column_first[i] ^ column_second[i]);
                ao_n = 1'b0; drive_enable = 1'b0; #STEP;
                check_bus(id, column_second[i], bus);
                // Set `ai_n = 1`, đưa bus về giá trị đầu, tạo cạnh lên clk.
                ai_n = 1; ao_n = 1; drive_enable = 1'b1;
                drive_bus = column_first[i]; clk = 1'b0;
                #STEP;
                clk = 1'b1;
                #STEP;
                check_regA(id, column_second[i], a);
                clk=1'b0; #STEP;
                clk=1'b1; #STEP;
                check_regA(id, column_second[i], a);
                clk=1'b0; ai_n=1'b1; #STEP;
            end
        end
    endtask
    task t_reset_priority;
        input [8*8:1] id;
        begin
            load_data(id, 8'hA5);
            ai_n = 1'b0; drive_enable = 1'b1;
            drive_bus = 8'h5A; clk = 1'b0;
            #STEP;
            clr = 1'b1; clk = 1'b1;
            #STEP;
            check_regA(id, 8'h00, a);

            clr = 1'b0; clk = 1'b0;
            #STEP;
            check_regA(id, 8'h00, a);
            clk = 1'b1; ai_n = 1'b0;
            drive_bus = 8'h5A;
            #STEP;
            check_regA(id, 8'h5A, a);
            clk=1'b0; ai_n = 1'b1;
            #STEP;
        end
    endtask
    task t_output_control;
        input [8*8:1] id;
        reg [7:0] values [0:3];
        integer i;
        begin
            values[0] = 8'hA5;
            values[1] = 8'h00;
            values[2] = 8'hFF;
            values[3] = 8'h55;
            for(i=0; i<4; i=i+1) begin
                load_data(id, values[i]);
                ao_n = 1'b1;
                drive_enable = 1'b1;
                drive_bus = 8'h3C;
                #STEP;
                check_regA(id, values[i], a);
                check_bus(id, 8'h3C, bus);

                ao_n = 1'b0;
                drive_enable = 1'b0;
                #STEP;
                check_bus(id, values[i], bus);

                ao_n = 1'b1;
                drive_enable = 1'b1;
                drive_bus = 8'h00;
                #STEP;
                check_bus(id, 8'h00, bus);
            end
        end
    endtask
    task t_input_control;
        input [8*8:1] id;
        reg [7:0] values [0:2];
        integer i;
        begin
            values[0] = 8'h00;
            values[1] = 8'hFF;
            values[2] = 8'h55;
            for(i=0; i<3; i=i+1) begin
                load_data(id, 8'h5A);
                ao_n = 1'b1;
                drive_enable = 1'b1;
                ai_n = 1'b1;
                drive_bus = values[i];
                clk = 1'b0;
                #STEP;
                clk = 1'b1;
                #STEP;
                check_regA(id, 8'h5A, a);

                ai_n = 1'b0;
                clk = 1'b0;
                #STEP;
                clk = 1'b1;
                #STEP;
                check_regA(id, values[i], a);
                ai_n = 1'b1;
                clk = 1'b0;
                #STEP;
            end
        end
    endtask
    task t_clock_edge_and_stable_levels;
        input [8*8:1] id;
        begin
            load_data(id, 8'h33);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            ai_n = 1'b0;
            drive_bus = 8'hCC;
            clk = 1'b0;
            #STEP;
            check_regA(id, 8'h33, a);
            ai_n = 1'b1;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'h33, a);
            ai_n = 1'b0;
            drive_bus = 8'hCC;
            #STEP;
            check_regA(id, 8'h33, a);
            clk = 1'b0;
            #STEP;
            check_regA(id, 8'h33, a);
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'hCC, a);
            ai_n = 1'b1;
            clk = 1'b0;
            #STEP;
        end
    endtask
    task t_opposing_control;
        input [8*8:1] id;
        begin
            load_data(id, 8'hA5);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            ai_n = 1'b1;
            drive_bus = 8'h3C;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'hA5, a);
            ai_n = 1'b0;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'h3C, a);

            ao_n = 1'b1;
            drive_enable = 1'b1;
            drive_bus = 8'h00;
            #STEP;
            check_bus(id, 8'h00, bus);
            ao_n = 1'b0;
            drive_enable = 1'b0;
            #STEP;
            check_bus(id, 8'h3C, bus);

            load_data(id, 8'hA5);
            clr = 1'b0;
            #STEP;
            check_regA(id, 8'hA5, a);
            clr = 1'b1;
            #STEP;
            check_regA(id, 8'h00, a);
            clr = 1'b0;
            #STEP;

            load_data(id, 8'hA5);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            ai_n = 1'b0;
            drive_bus = 8'h3C;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'hA5, a);
            clk = 1'b0;
            #STEP;
            check_regA(id, 8'hA5, a);
            clk = 1'b0;
            #STEP;
            check_regA(id, 8'hA5, a);
        end
    endtask
    task t_unknown_data_and_control;
        input [8*8:1] id;
        begin
            clr = 1'b0;
            #STEP;
            clr = 1'b1;
            #STEP;
            clr = 1'b0;
            #STEP;

            ao_n = 1'b1;
            drive_enable = 1'b1;
            ai_n = 1'b0;
            drive_bus = 8'bzzzz_zzzz;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'bxxxx_xxxx, a);
            clr = 1'b1;
            #STEP;
            check_regA(id, 8'h00, a);
            clr = 1'b0;
            #STEP;

            drive_bus = 8'bxxxx_xxxx;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'bxxxx_xxxx, a);
            clr = 1'b1;
            #STEP;
            check_regA(id, 8'h00, a);
            clr = 1'b0;
            #STEP;

            load_data(id, 8'hA5);
            ai_n = 1'bx;
            drive_bus = 8'h3C;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'hA5, a);
            ai_n = 1'bz;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            #STEP;
            check_regA(id, 8'hA5, a);

            ao_n = 1'bx;
            drive_enable = 1'b1;
            #STEP;
            if(bus !== 8'bxxxx_xxxx && bus !== 8'bzzzz_zzzz)
                begin
                    errors = errors + 1;
                    $display("| FAIL | %0s | unknown ao_n x | act: %b |", id, bus);
                end
            else if(VERBOSE) $display("| OK | %0s | unknown ao_n x | act: %b |", id, bus);
            checks = checks + 1;
            ao_n = 1'bz;
            #STEP;
            if(bus !== 8'bxxxx_xxxx && bus !== 8'bzzzz_zzzz)
                begin
                    errors = errors + 1;
                    $display("| FAIL | %0s | unknown ao_n z | act: %b |", id, bus);
                end
            else if(VERBOSE) $display("| OK | %0s | unknown ao_n z | act: %b |", id, bus);
            checks = checks + 1;

            ao_n = 1'b1;
            clr = 1'bx;
            #STEP;
            check_regA(id, 8'hA5, a);
            clr = 1'bz;
            #STEP;
            check_regA(id, 8'hA5, a);
            clr = 1'b0;
            #STEP;

            clk = 1'bx;
            #STEP;
            check_regA(id, 8'hA5, a);
            clk = 1'bz;
            #STEP;
            check_regA(id, 8'hA5, a);
            clk = 1'b0;
            #STEP;
        end
    endtask
    task t_timing_zero_typ_max;
        input [8*8:1] id;
        integer clr_delay, clock_rise_delay, clock_fall_delay;
        integer enable_rise_delay, enable_fall_delay;
        integer disable_rise_delay, disable_fall_delay;
        integer min_delay, max_delay;
        begin
`ifdef TIMING_MAX
            clr_delay = 35;
            clock_rise_delay = 25;
            clock_fall_delay = 30;
            enable_rise_delay = 40;
            enable_fall_delay = 40;
            disable_rise_delay = 28;
            disable_fall_delay = 25;
`elsif TIMING_TYP
            clr_delay = 26;
            clock_rise_delay = 17;
            clock_fall_delay = 22;
            enable_rise_delay = 25;
            enable_fall_delay = 27;
            disable_rise_delay = 15;
            disable_fall_delay = 15;
`else
            clr_delay = 0;
            clock_rise_delay = 0;
            clock_fall_delay = 0;
            enable_rise_delay = 0;
            enable_fall_delay = 0;
            disable_rise_delay = 0;
            disable_fall_delay = 0;
`endif
            clr = 1'b0;
            clk = 1'b0;
            ai_n = 1'b1;
            ao_n = 1'b1;
            drive_enable = 1'b1;
            drive_bus = 8'h00;
            #STEP;
            clr = 1'b1;
            #STEP;
            clr = 1'b0;
            #STEP;

            load_data(id, 8'h55);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            drive_bus = 8'h00;
            #STEP;
            clr = 1'b1;
            if(clr_delay == 0) begin
                #0.001;
                check_regA(id, 8'h00, a);
            end else begin
                #(clr_delay-0.001);
                check_regA(id, 8'h55, a);
                #0.002;
                check_regA(id, 8'h00, a);
            end
            clr = 1'b0;
            #STEP;

            load_data(id, 8'h55);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            ai_n = 1'b0;
            drive_bus = 8'hAA;
            clk = 1'b0;
            #STEP;
            clk = 1'b1;
            if(clock_rise_delay == 0) begin
                #0.001;
                check_regA(id, 8'hAA, a);
            end else begin
                min_delay = clock_rise_delay;
                max_delay = clock_fall_delay;
                #(min_delay-0.001);
                check_regA(id, 8'h55, a);
                #0.002;
                check_regA(id, 8'hFF, a);
                #(max_delay-min_delay-0.002);
                #0.002;
                check_regA(id, 8'hAA, a);
            end
            clk = 1'b0;
            ai_n = 1'b1;
            #STEP;

            load_data(id, 8'h55);
            ao_n = 1'b1;
            drive_enable = 1'b1;
            drive_bus = 8'h00;
            #STEP;
            ao_n = 1'b0;
            drive_enable = 1'b0;
            if(enable_rise_delay == 0) begin
                #0.001;
                check_bus(id, 8'h55, bus);
            end else begin
                min_delay = (enable_rise_delay < enable_fall_delay) ?
                            enable_rise_delay : enable_fall_delay;
                max_delay = (enable_rise_delay > enable_fall_delay) ?
                            enable_rise_delay : enable_fall_delay;
                #(min_delay-0.001);
                check_bus(id, 8'bzzzz_zzzz, bus);
                #0.002;
                if(enable_rise_delay == enable_fall_delay)
                    check_bus(id, 8'h55, bus);
                else if(enable_rise_delay < enable_fall_delay)
                    check_bus(id, 8'bz1z1_z1z1, bus);
                else
                    check_bus(id, 8'b0z0z_0z0z, bus);
                if(max_delay > min_delay) begin
                    #(max_delay-min_delay-0.002);
                    #0.002;
                    check_bus(id, 8'h55, bus);
                end
            end

            ao_n = 1'b1;
            drive_enable = 1'b0;
            if(disable_rise_delay == 0) begin
                #0.001;
                check_bus(id, 8'bzzzz_zzzz, bus);
            end else begin
                min_delay = (disable_rise_delay < disable_fall_delay) ?
                            disable_rise_delay : disable_fall_delay;
                max_delay = (disable_rise_delay > disable_fall_delay) ?
                            disable_rise_delay : disable_fall_delay;
                #(min_delay-0.001);
                check_bus(id, 8'h55, bus);
                #0.002;
                if(disable_rise_delay == disable_fall_delay)
                    check_bus(id, 8'bzzzz_zzzz, bus);
                else if(disable_fall_delay < disable_rise_delay)
                    check_bus(id, 8'bz1z1_z1z1, bus);
                else
                    check_bus(id, 8'b0z0z_0z0z, bus);
                if(max_delay > min_delay) begin
                    #(max_delay-min_delay-0.002);
                    #0.002;
                    check_bus(id, 8'bzzzz_zzzz, bus);
                end
            end
        end
    endtask
    // initial #5 clk = ~clk;
    initial begin
        clr = 1'b0;  clk = 1'b0; drive_enable = 1'b1;
        #STEP;
        clr = 1'b1; ao_n = 1'b0;//registerA = 00 và bus =00;
        #STEP;

        checks = 0; errors = 0;
        //RA-010 — Reset bất đồng bộ và trạng thái khởi động
        begin_test("RA-010"); t_asynchronous_reset_startup_state("RA-010"); end_test("RA-010");
        
        begin_test("RA-020"); t_exhaustive_load("RA-020"); end_test("RA-020");
        begin_test("RA-021"); t_exhaustive_hold("RA-021"); end_test("RA-021");
        begin_test("RA-030"); t_pair_opposing_values("RA-030"); end_test("RA-030");
        begin_test("RA-040"); t_reset_priority("RA-040"); end_test("RA-040");
        begin_test("RA-050"); t_output_control("RA-050"); end_test("RA-050");
        begin_test("RA-060"); t_input_control("RA-060"); end_test("RA-060");
        begin_test("RA-070"); t_clock_edge_and_stable_levels("RA-070"); end_test("RA-070");
        begin_test("RA-080"); t_opposing_control("RA-080"); end_test("RA-080");
        begin_test("RA-090"); t_unknown_data_and_control("RA-090"); end_test("RA-090");
        begin_test("RA-100"); t_timing_zero_typ_max("RA-100"); end_test("RA-100");

        
        $display("Testbench registerA finished!");
        if(errors == 0) $display("| PASS | checks: %0d | errors: 0 | time: %t |",
                                            checks, errors, $time);
        else $display("| FAIL | checks: %0d | errors: %0d | time: %t |",
                                checks, errors, $time);
        $finish;

    end
    initial begin
        #(TIMEOUT);
        $display("RegisterA Timeout!");
        $finish;
    end
endmodule
`default_nettype wire