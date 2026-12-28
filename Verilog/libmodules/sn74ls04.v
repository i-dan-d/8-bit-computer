`timescale  1ns/1ps
`default_nettype none
module sn74ls04 #(parameter T_PHL = 0, T_PLH = 0) (
    input wire a1, a2, a3, a4, a5, a6,  //PIN 1, 3, 5, 9, 11, 13
    output wire y1, y2, y3, y4, y5, y6 //PIN 2, 4, 6, 8, 10, 12
);
    not #(T_PLH, T_PHL) g1(y1, a1);
    not #(T_PLH, T_PHL) g2(y2, a2);
    not #(T_PLH, T_PHL) g3(y3, a3);
    not #(T_PLH, T_PHL) g4(y4, a4);
    not #(T_PLH, T_PHL) g5(y5, a5);
    not #(T_PLH, T_PHL) g6(y6, a6);

endmodule
`default_nettype wire