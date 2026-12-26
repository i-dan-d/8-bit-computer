`timescale  1ns/1ps
`default_nettype none
module sn74ls04 #(parameter T_PHL = 0, T_PLH = 0) (
    input wire [5:0] A,  //PIN 1, 3, 5, 9, 11, 13
    output wire [5:0] Y //PIN 2, 4, 6, 8, 10, 12
);
    not #(T_PHL, T_PLH) g1(Y[0], A[0]);
    not #(T_PHL, T_PLH) g2(Y[1], A[1]);
    not #(T_PHL, T_PLH) g3(Y[2], A[2]);
    not #(T_PHL, T_PLH) g4(Y[3], A[3]);
    not #(T_PHL, T_PLH) g5(Y[4], A[4]);
    not #(T_PHL, T_PLH) g6(Y[5], A[5]);

endmodule
`default_nettype wire