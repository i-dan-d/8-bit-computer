`timescale  1ns/1ps
`default_nettype none
module sn74ls76 #(parameter T_PLH = 0, T_PHL = 0) (
    input wire J1, J2,
    input wire C1, C2,
    input wire K1, K2,
    input wire S_n1, S_n2,
    input wire R_n1, R_n2,
    output wire Q1, Q2,
    output wire Q_n1, Q_n2
);
    jk_ff #(.T_PLH(T_PLH), .T_PHL(T_PHL)) u_ff1(
        .J(J1), .K(K1), .C(C1),
        .S_n(S_n1), .R_n(R_n1),
        .Q(Q1), .Q_n(Q_n1)
    );
    jk_ff #(.T_PLH(T_PLH), .T_PHL(T_PHL)) u_ff2(
        .J(J2), .K(K2), .C(C2),
        .S_n(S_n2), .R_n(R_n2),
        .Q(Q2), .Q_n(Q_n2)
    );
    
    
endmodule
`default_nettype wire