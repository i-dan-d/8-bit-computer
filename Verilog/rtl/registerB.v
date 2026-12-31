`timescale 1ns/1ps
`default_nettype none
`include "timing_cfg.vh"
module registerB (
    inout wire bus1, bus2, bus3, bus4, bus5, bus6, bus7, bus8, 
    input wire clk,
    input wire clr,
    input wire bo_n,
    input wire bi_n,
    output wire b1, b2, b3, b4, b5, b6, b7, b8
);
    sn74ls173 #(`LS173_TIMING_OVERRIDES) u_4bit_regB_high(
        .d1(bus5), .d2(bus6), .d3(bus7), .d4(bus8),
        .oe1_n(1'b0), .oe2_n(1'b0), //1'b0 = GND
        .e1_n(bi_n), .e2_n(bi_n),
        .cp_clk(clk), .mr(clr),
        .q1(b5), .q2(b6), .q3(b7), .q4(b8)
    );

    sn74ls173 #(`LS173_TIMING_OVERRIDES) u_4bit_regB_low(
        .d1(bus1), .d2(bus2), .d3(bus3), .d4(bus4),
        .oe1_n(1'b0), .oe2_n(1'b0), //1'b0 = GND
        .e1_n(bi_n), .e2_n(bi_n),
        .cp_clk(clk), .mr(clr),
        .q1(b1), .q2(b2), .q3(b3), .q4(b4)
    );

    sn74ls245 #(`LS245_TIMING_OVERRIDES) u_dir(
        .b1(bus1), .b2(bus2), .b3(bus3), .b4(bus4),
        .b5(bus5), .b6(bus6), .b7(bus7), .b8(bus8),
        .a1(b1), .a2(b2), .a3(b3), .a4(b4),
        .a5(b5), .a6(b6), .a7(b7), .a8(b8),
        .ce_n(bo_n), .dir(1'b1)              //1'b1 = Vcc

    );

endmodule
`default_nettype wire