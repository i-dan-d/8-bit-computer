`timescale 1ns/1ps
`default_nettype none
module sn74ls139 #(
    parameter T_PLH = 0,
    parameter T_PHL = 0,
    parameter T_PLH_SEL2 = T_PLH,
    parameter T_PHL_SEL2 = T_PHL,
    parameter T_PLH_SEL3 = T_PLH,
    parameter T_PHL_SEL3 = T_PHL,
    parameter T_PLH_EN2 = T_PLH,
    parameter T_PHL_EN2 = T_PHL
)(
    input wire a1, a2,                  //PIN 2, 14
    input wire b1, b2,                  //PIN 3, 13
    input wire e_n1, e_n2,              //PIN 1, 15
    output wire o1_1, o1_2, o1_3, o1_4, //PIN 4, 5, 6, 7
    output wire o2_1, o2_2, o2_3, o2_4  //PIN 12, 11, 10, 9
    //o* Active-low outputs
);
    decoder_2to4 #(
        .T_PLH(T_PLH), .T_PHL(T_PHL),
        .T_PLH_SEL2(T_PLH_SEL2), .T_PHL_SEL2(T_PHL_SEL2),
        .T_PLH_SEL3(T_PLH_SEL3), .T_PHL_SEL3(T_PHL_SEL3),
        .T_PLH_EN2(T_PLH_EN2), .T_PHL_EN2(T_PHL_EN2)
    ) decoder_2to4_1(
        .a(a1), .b(b1), .e_n(e_n1),
        .o1(o1_1), .o2(o1_2), .o3(o1_3), .o4(o1_4)
    );
    decoder_2to4 #(
        .T_PLH(T_PLH), .T_PHL(T_PHL),
        .T_PLH_SEL2(T_PLH_SEL2), .T_PHL_SEL2(T_PHL_SEL2),
        .T_PLH_SEL3(T_PLH_SEL3), .T_PHL_SEL3(T_PHL_SEL3),
        .T_PLH_EN2(T_PLH_EN2), .T_PHL_EN2(T_PHL_EN2)
    ) decoder_2to4_2(
        .a(a2), .b(b2), .e_n(e_n2),
        .o1(o2_1), .o2(o2_2), .o3(o2_3), .o4(o2_4)
    );
endmodule
`default_nettype wire
