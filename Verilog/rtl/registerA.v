`timescale 1ns/1ps
`default_nettype none
`include "timing_cfg.vh"
module registerA (
    inout wire bus1, bus2, bus3, bus4, bus5, bus6, bus7, bus8, 
    input wire clk,
    input wire clr,
    input wire ao_n,
    input wire ai_n,
    output wire a1, a2, a3, a4, a5, a6, a7, a8
);
    sn74ls173 #(`LS173_TIMING_OVERRIDES) u_4bit_regA_high(
        .d1(bus5), .d2(bus6), .d3(bus7), .d4(bus8),
        .oe1_n(1'b0), .oe2_n(1'b0), //1'b0 = GND
        .e1_n(ai_n), .e2_n(ai_n),
        .cp_clk(clk), .mr(clr),
        .q1(a5), .q2(a6), .q3(a7), .q4(a8)
    );

    sn74ls173 #(`LS173_TIMING_OVERRIDES) u_4bit_regA_low(
        .d1(bus1), .d2(bus2), .d3(bus3), .d4(bus4),
        .oe1_n(1'b0), .oe2_n(1'b0), //1'b0 = GND
        .e1_n(ai_n), .e2_n(ai_n),
        .cp_clk(clk), .mr(clr),
        .q1(a1), .q2(a2), .q3(a3), .q4(a4)
    );

    sn74ls245 #(`LS245_TIMING_OVERRIDES) u_dir(
        .b1(bus1), .b2(bus2), .b3(bus3), .b4(bus4),
        .b5(bus5), .b6(bus6), .b7(bus7), .b8(bus8),
        .a1(a1), .a2(a2), .a3(a3), .a4(a4),
        .a5(a5), .a6(a6), .a7(a7), .a8(a8),
        .ce_n(ao_n), .dir(1'b1)              //1'b1 = Vcc

    );

endmodule
`default_nettype wire