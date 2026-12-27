`timescale 1ns/1ps
`default_nettype none

module sn74ls283 #(
    parameter T_PLH_C0_2_S = 0, T_PHL_C0_2_S = 0,
    parameter T_PLH_AB_2_S = 0, T_PHL_AB_2_S = 0,
    parameter T_PLH_C0_2_C4 = 0, T_PHL_C0_2_C4 = 0,
    parameter T_PLH_AB_2_C4 = 0, T_PHL_AB_2_C4 = 0

) (
    input wire c0,
    input wire a1, a2, a3, a4,
    input wire b1, b2, b3, b4,
    output wire c4,
    output wire s1, s2, s3, s4
);
    wire  [4:0] s_int;

    assign s_int = {a4, a3, a2, a1} + {b4, b3, b2, b1} + c0;
    assign {s4, s3, s2, s1} = s_int[3:0];
    assign c4 = s_int[4];
    specify
        (c0             *> s4, s3, s2, s1) = (T_PLH_C0_2_S, T_PHL_C0_2_S);
        (a4, a3, a2, a1 *> s4, s3, s2, s1) = (T_PLH_AB_2_S, T_PHL_AB_2_S);
        (b4, b3, b2, b1 *> s4, s3, s2, s1) = (T_PLH_AB_2_S, T_PHL_AB_2_S);
        
        (c0             *> c4) = (T_PLH_C0_2_C4, T_PHL_C0_2_C4);
        (a4, a3, a2, a1 *> c4) = (T_PLH_AB_2_C4, T_PHL_AB_2_C4);
        (b4, b3, b2, b1 *> c4) = (T_PLH_AB_2_C4, T_PHL_AB_2_C4);
    endspecify
    
endmodule
`default_nettype wire