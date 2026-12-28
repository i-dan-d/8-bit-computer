// Self-checking testbench for sn74ls76; implements test-plan IDs L76-xxx.
//
// ModelSim (from the Verilog project directory):
//   vlog libmodules/jk_ff.v libmodules/sn74ls76.v tb/tb_sn74ls76.v
//   vsim -c work.tb_sn74ls76 -do "run -all; quit -f"
//   vsim -c work.tb_sn74ls76 -GTPLH=20 -GTPHL=20 -do "run -all; quit -f"
// Each run writes its transcript to sim\logs\ (typical/max selected by parameters).

`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls76;

    parameter TPLH = 15;
    parameter TPHL = 15;
    parameter VERBOSE = 0;
    parameter TIMEOUT = 100000;

    localparam STEP = 1;
    localparam real EPS = 0.1;
    localparam SETTLE = TPLH + TPHL + 20;

    reg  [1:0] j, c, k, s_n, r_n;
    wire [1:0] q, q_n;

    reg  [1:0] tj, tc, tk, ts_n, tr_n;
    wire [1:0] tq, tq_n;

    reg [1:0] exp_q, exp_q_n;
    reg [1:0] texp_q, texp_q_n;
    integer checks, errors;
    integer c0, e0;
    integer logfd;

    sn74ls76 dut (
        .J1(j[0]), .J2(j[1]),
        .C1(c[0]), .C2(c[1]),
        .K1(k[0]), .K2(k[1]),
        .S_n1(s_n[0]), .S_n2(s_n[1]),
        .R_n1(r_n[0]), .R_n2(r_n[1]),
        .Q1(q[0]), .Q2(q[1]),
        .Q_n1(q_n[0]), .Q_n2(q_n[1])
    );

    sn74ls76 #(.T_PLH(TPLH), .T_PHL(TPHL)) dut_timing (
        .J1(tj[0]), .J2(tj[1]),
        .C1(tc[0]), .C2(tc[1]),
        .K1(tk[0]), .K2(tk[1]),
        .S_n1(ts_n[0]), .S_n2(ts_n[1]),
        .R_n1(tr_n[0]), .R_n2(tr_n[1]),
        .Q1(tq[0]), .Q2(tq[1]),
        .Q_n1(tq_n[0]), .Q_n2(tq_n[1])
    );

    task check_state;
        input [8*8:1] id;
        input [1:0] expected_q;
        input [1:0] expected_q_n;
        input [1:0] actual_q;
        input [1:0] actual_q_n;
        integer gate;
        begin
            for (gate = 0; gate < 2; gate = gate + 1) begin
                checks = checks + 1;
                if (actual_q[gate] !== expected_q[gate]) begin
                    errors = errors + 1;
                    $display("[FAIL] %0s FF%0d Q: exp=%b got=%b @%0t ps",
                             id, gate + 1, expected_q[gate], actual_q[gate], $time);
                    $fdisplay(logfd, "[FAIL] %0s FF%0d Q: exp=%b got=%b @%0t ps",
                              id, gate + 1, expected_q[gate], actual_q[gate], $time);
                end else if (VERBOSE) begin
                    $display("[ ok ] %0s FF%0d Q: %b", id, gate + 1, actual_q[gate]);
                    $fdisplay(logfd, "[ ok ] %0s FF%0d Q: %b", id, gate + 1, actual_q[gate]);
                end

                checks = checks + 1;
                if (actual_q_n[gate] !== expected_q_n[gate]) begin
                    errors = errors + 1;
                    $display("[FAIL] %0s FF%0d Q_n: exp=%b got=%b @%0t ps",
                             id, gate + 1, expected_q_n[gate], actual_q_n[gate], $time);
                    $fdisplay(logfd, "[FAIL] %0s FF%0d Q_n: exp=%b got=%b @%0t ps",
                              id, gate + 1, expected_q_n[gate], actual_q_n[gate], $time);
                end else if (VERBOSE) begin
                    $display("[ ok ] %0s FF%0d Q_n: %b", id, gate + 1, actual_q_n[gate]);
                    $fdisplay(logfd, "[ ok ] %0s FF%0d Q_n: %b",
                              id, gate + 1, actual_q_n[gate]);
                end
            end
        end
    endtask

    task check_peer;
        input [8*8:1] id;
        input integer active_gate;
        input expected_q;
        input expected_q_n;
        integer peer;
        begin
            peer = 1 - active_gate;
            checks = checks + 1;
            if (q[peer] !== expected_q) begin
                errors = errors + 1;
                $display("[FAIL] %0s FF%0d Q changed with FF%0d stimulus: exp=%b got=%b @%0t ps",
                         id, peer + 1, active_gate + 1, expected_q, q[peer], $time);
                $fdisplay(logfd, "[FAIL] %0s FF%0d Q changed with FF%0d stimulus: exp=%b got=%b @%0t ps",
                          id, peer + 1, active_gate + 1, expected_q, q[peer], $time);
            end
            checks = checks + 1;
            if (q_n[peer] !== expected_q_n) begin
                errors = errors + 1;
                $display("[FAIL] %0s FF%0d Q_n changed with FF%0d stimulus: exp=%b got=%b @%0t ps",
                         id, peer + 1, active_gate + 1, expected_q_n, q_n[peer], $time);
                $fdisplay(logfd, "[FAIL] %0s FF%0d Q_n changed with FF%0d stimulus: exp=%b got=%b @%0t ps",
                          id, peer + 1, active_gate + 1, expected_q_n, q_n[peer], $time);
            end
        end
    endtask

    task update_expected;
        input integer gate;
        input value;
        begin
            exp_q[gate] = value;
            exp_q_n[gate] = ~value;
        end
    endtask

    task update_timed_expected;
        input integer gate;
        input value;
        begin
            texp_q[gate] = value;
            texp_q_n[gate] = ~value;
        end
    endtask

    task begin_test;
        input [8*8:1] id;
        begin
            c0 = checks;
            e0 = errors;
        end
    endtask

    task end_test;
        input [8*8:1] id;
        begin
            $display("[%0s] %0s: %0d checks, %0d errors",
                     (errors == e0) ? "PASS" : "FAIL",
                     id, checks - c0, errors - e0);
            $fdisplay(logfd, "[%0s] %0s: %0d checks, %0d errors",
                      (errors == e0) ? "PASS" : "FAIL",
                      id, checks - c0, errors - e0);
        end
    endtask

    task pulse_fall;
        input integer gate;
        begin
            c[gate] = 1'b1;
            #STEP;
            c[gate] = 1'b0;
            #STEP;
        end
    endtask

    task pulse_fall_ps;
        input integer gate;
        begin
            c[gate] = 1'b1;
            #0.001;
            c[gate] = 1'b0;
            #0.001;
        end
    endtask

    task t_async_controls;
        integer gate;
        begin
            r_n = 2'b00;
            #STEP;
            exp_q = 2'b00;
            exp_q_n = 2'b11;
            check_state("L76-010", exp_q, exp_q_n, q, q_n);
            r_n = 2'b11;
            #STEP;

            for (gate = 0; gate < 2; gate = gate + 1) begin
                j = 2'b11;
                k = 2'b00;
                s_n[gate] = 1'b0;
                #STEP;
                update_expected(gate, 1'b1);
                check_state("L76-010", exp_q, exp_q_n, q, q_n);
                s_n[gate] = 1'b1;
                #STEP;

                j = 2'b00;
                k = 2'b11;
                r_n[gate] = 1'b0;
                #STEP;
                update_expected(gate, 1'b0);
                check_state("L76-010", exp_q, exp_q_n, q, q_n);
                r_n[gate] = 1'b1;
                #STEP;
            end
        end
    endtask

    task t_jk_modes;
        integer gate;
        begin
            s_n = 2'b11;
            r_n = 2'b11;
            c = 2'b00;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                j = 2'b00;
                k = 2'b00;
                j[gate] = 1'b1;
                k[gate] = 1'b0;
                pulse_fall(gate);
                update_expected(gate, 1'b1);
                check_state("L76-011", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b0;
                k[gate] = 1'b0;
                pulse_fall(gate);
                check_state("L76-011", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b0;
                k[gate] = 1'b1;
                pulse_fall(gate);
                update_expected(gate, 1'b0);
                check_state("L76-011", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b1;
                k[gate] = 1'b1;
                pulse_fall(gate);
                update_expected(gate, ~exp_q[gate]);
                check_state("L76-011", exp_q, exp_q_n, q, q_n);
                pulse_fall(gate);
                update_expected(gate, ~exp_q[gate]);
                check_state("L76-011", exp_q, exp_q_n, q, q_n);
            end
        end
    endtask

    task t_no_posedge_capture;
        integer gate;
        begin
            s_n = 2'b11;
            r_n = 2'b11;
            c = 2'b00;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                j = 2'b00;
                k = 2'b00;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b1;
                k[gate] = 1'b1;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);
                c[gate] = 1'b1;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b0;
                k[gate] = 1'b0;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);
                c[gate] = 1'b0;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b1;
                k[gate] = 1'b1;
                #STEP;
                check_state("L76-012", exp_q, exp_q_n, q, q_n);
            end
        end
    endtask

    task t_invalid_and_unknown;
        integer gate;
        begin
            c = 2'b00;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                s_n[gate] = 1'b0;
                r_n[gate] = 1'b0;
                #STEP;
                update_expected(gate, 1'bx);
                check_state("L76-020", exp_q, exp_q_n, q, q_n);

                s_n[gate] = 1'b1;
                r_n[gate] = 1'b1;
                #STEP;
                r_n[gate] = 1'b0;
                #STEP;
                update_expected(gate, 1'b0);
                check_state("L76-020", exp_q, exp_q_n, q, q_n);
                r_n[gate] = 1'b1;
                #STEP;

                j[gate] = 1'bx;
                k[gate] = 1'b0;
                pulse_fall(gate);
                check_peer("L76-020", gate, exp_q[1-gate], exp_q_n[1-gate]);

                j[gate] = 1'bz;
                k[gate] = 1'b0;
                pulse_fall(gate);
                check_peer("L76-020", gate, exp_q[1-gate], exp_q_n[1-gate]);

                j[gate] = 1'b0;
                k[gate] = 1'bx;
                pulse_fall(gate);
                check_peer("L76-020", gate, exp_q[1-gate], exp_q_n[1-gate]);

                j[gate] = 1'b0;
                k[gate] = 1'bz;
                pulse_fall(gate);
                check_peer("L76-020", gate, exp_q[1-gate], exp_q_n[1-gate]);

                r_n[gate] = 1'b0;
                #STEP;
                update_expected(gate, 1'b0);
                check_state("L76-020", exp_q, exp_q_n, q, q_n);
                r_n[gate] = 1'b1;
                #STEP;
            end
        end
    endtask

    task t_zero_delay;
        integer gate;
        begin
            s_n = 2'b11;
            r_n = 2'b11;
            c = 2'b00;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                r_n[gate] = 1'b0;
                #0.001;
                update_expected(gate, 1'b0);
                check_state("L76-030", exp_q, exp_q_n, q, q_n);
                r_n[gate] = 1'b1;
                #STEP;

                j[gate] = 1'b1;
                k[gate] = 1'b0;
                c[gate] = 1'b1;
                #0.001;
                check_state("L76-030", exp_q, exp_q_n, q, q_n);
                c[gate] = 1'b0;
                #0.001;
                update_expected(gate, 1'b1);
                check_state("L76-030", exp_q, exp_q_n, q, q_n);

                j[gate] = 1'b1;
                k[gate] = 1'b1;
                c[gate] = 1'b1;
                #0.001;
                c[gate] = 1'b0;
                #0.001;
                update_expected(gate, ~exp_q[gate]);
                check_state("L76-030", exp_q, exp_q_n, q, q_n);
            end
        end
    endtask

    task t_clock_timing;
        integer gate;
        begin
            tj = 2'b00;
            tk = 2'b00;
            tc = 2'b00;
            ts_n = 2'b11;
            tr_n = 2'b11;
            #STEP;
            tr_n = 2'b00;
            #(SETTLE);
            texp_q = 2'b00;
            texp_q_n = 2'b11;
            check_state("L76-040", texp_q, texp_q_n, tq, tq_n);
            tr_n = 2'b11;

            for (gate = 0; gate < 2; gate = gate + 1) begin
                tj[gate] = 1'b1;
                tk[gate] = 1'b0;
                tc[gate] = 1'b1;
                #(SETTLE);
                tc[gate] = 1'b0;
                #(TPLH - EPS);
                check_state("L76-040", texp_q, texp_q_n, tq, tq_n);
                #(2 * EPS);
                update_timed_expected(gate, 1'b1);
                check_state("L76-040", texp_q, texp_q_n, tq, tq_n);

                tj[gate] = 1'b0;
                tk[gate] = 1'b1;
                tc[gate] = 1'b1;
                #(SETTLE);
                tc[gate] = 1'b0;
                #(TPHL - EPS);
                check_state("L76-040", texp_q, texp_q_n, tq, tq_n);
                #(2 * EPS);
                update_timed_expected(gate, 1'b0);
                check_state("L76-040", texp_q, texp_q_n, tq, tq_n);
            end
        end
    endtask

    task t_async_timing;
        integer gate;
        begin
            tj = 2'b00;
            tk = 2'b00;
            tc = 2'b00;
            ts_n = 2'b11;
            tr_n = 2'b11;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                tr_n[gate] = 1'b0;
                #(SETTLE);
                update_timed_expected(gate, 1'b0);
                check_state("L76-041", texp_q, texp_q_n, tq, tq_n);
                tr_n[gate] = 1'b1;
                #(SETTLE);

                ts_n[gate] = 1'b0;
                #(TPLH - EPS);
                check_state("L76-041", texp_q, texp_q_n, tq, tq_n);
                #(2 * EPS);
                update_timed_expected(gate, 1'b1);
                check_state("L76-041", texp_q, texp_q_n, tq, tq_n);
                ts_n[gate] = 1'b1;
                #(SETTLE);

                tr_n[gate] = 1'b0;
                #(TPHL - EPS);
                check_state("L76-041", texp_q, texp_q_n, tq, tq_n);
                #(2 * EPS);
                update_timed_expected(gate, 1'b0);
                check_state("L76-041", texp_q, texp_q_n, tq, tq_n);
                tr_n[gate] = 1'b1;
                #(SETTLE);
            end
        end
    endtask

    task t_independence_divider;
        integer gate, peer, edge_number;
        begin
            c = 2'b00;
            s_n = 2'b11;
            r_n = 2'b11;
            j = 2'b00;
            k = 2'b00;
            for (gate = 0; gate < 2; gate = gate + 1) begin
                peer = 1 - gate;
                r_n[gate] = 1'b0;
                s_n[peer] = 1'b0;
                #STEP;
                update_expected(gate, 1'b0);
                update_expected(peer, 1'b1);
                check_state("L76-050", exp_q, exp_q_n, q, q_n);
                r_n[gate] = 1'b1;
                s_n[peer] = 1'b1;
                #STEP;

                j[gate] = 1'b1;
                k[gate] = 1'b1;
                for (edge_number = 0; edge_number < 4; edge_number = edge_number + 1) begin
                    pulse_fall(gate);
                    update_expected(gate, ~exp_q[gate]);
                    check_state("L76-050", exp_q, exp_q_n, q, q_n);
                end
                j[gate] = 1'b0;
                k[gate] = 1'b0;
            end
        end
    endtask

    initial begin
        if (TPLH == 15 && TPHL == 15)
            logfd = $fopen("sim\\logs\\tb_sn74ls76_typ.log", "w");
        else if (TPLH == 20 && TPHL == 20)
            logfd = $fopen("sim\\logs\\tb_sn74ls76_max.log", "w");
        else
            logfd = $fopen("sim\\logs\\tb_sn74ls76_custom.log", "w");

        if (logfd == 0) begin
            $display("[FAIL] Cannot open sim\\logs\\ testbench log.");
            $finish;
        end
        $fdisplay(logfd, "TB_SN74LS76: TPLH=%0d ns, TPHL=%0d ns", TPLH, TPHL);

        checks = 0;
        errors = 0;
        j = 2'b00;
        c = 2'b00;
        k = 2'b00;
        s_n = 2'b11;
        r_n = 2'b11;
        tj = 2'b00;
        tc = 2'b00;
        tk = 2'b00;
        ts_n = 2'b11;
        tr_n = 2'b11;
        exp_q = 2'bxx;
        exp_q_n = 2'bxx;
        texp_q = 2'bxx;
        texp_q_n = 2'bxx;
        #STEP;

        begin_test("L76-010"); t_async_controls;       end_test("L76-010");
        begin_test("L76-011"); t_jk_modes;             end_test("L76-011");
        begin_test("L76-012"); t_no_posedge_capture;   end_test("L76-012");
        begin_test("L76-020"); t_invalid_and_unknown;  end_test("L76-020");
        begin_test("L76-030"); t_zero_delay;           end_test("L76-030");
        begin_test("L76-040"); t_clock_timing;         end_test("L76-040");
        begin_test("L76-041"); t_async_timing;         end_test("L76-041");
        begin_test("L76-050"); t_independence_divider; end_test("L76-050");

        $display("----------------------------------------------------------------");
        if (errors == 0) begin
            $display("TB_SN74LS76: PASS (%0d checks, 0 errors)", checks);
            $fdisplay(logfd, "TB_SN74LS76: PASS (%0d checks, 0 errors)", checks);
        end else begin
            $display("TB_SN74LS76: FAIL (%0d checks, %0d errors)", checks, errors);
            $fdisplay(logfd, "TB_SN74LS76: FAIL (%0d checks, %0d errors)", checks, errors);
        end
        $fclose(logfd);
        $finish;
    end

    initial begin
        #(TIMEOUT);
        $display("TB_SN74LS76: TIMEOUT");
        if (logfd != 0) begin
            $fdisplay(logfd, "TB_SN74LS76: TIMEOUT");
            $fclose(logfd);
        end
        $finish;
    end

`ifdef DUMP
    initial begin
        $dumpfile("tb_sn74ls76.vcd");
        $dumpvars(0, tb_sn74ls76);
    end
`endif

endmodule

`default_nettype wire
