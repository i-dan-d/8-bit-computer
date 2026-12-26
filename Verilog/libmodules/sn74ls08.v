`timescale  1ns/1ps
`default_nettype none
module sn74ls08 #(parameter T_PHL = 0, T_PLH = 0) (
    input wire a1, a2, a3, a4, // PIN 1, 4, 9, 12
    input wire b1, b2, b3, b4, // PIN 2, 5, 10, 13
    output wire y1, y2, y3, y4 // PIN 3, 6, 8, 11
);
    and #(T_PHL, T_PLH) g1(y1, a1, b1);
    and #(T_PHL, T_PLH) g2(y2, a2, b2);
    and #(T_PHL, T_PLH) g3(y3, a3, b3);
    and #(T_PHL, T_PLH) g4(y4, a4, b4);
endmodule
`default_nettype wire