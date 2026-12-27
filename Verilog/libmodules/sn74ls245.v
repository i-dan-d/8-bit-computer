`timescale 1ps/1ps
`default_nettype none

module sn74ls245 #(
    parameter T_PLH = 0, T_PHL = 0,
    parameter T_PZL = 0, T_PZH = 0,
    parameter T_PLZ = 0, T_PHZ = 0
) (
    inout wire a1, a2, a3, a4, a5, a6, a7, a8,  //PIN 2, 3, 4, 5, 6, 7, 8, 9 
    inout wire b1, b2, b3, b4, b5, b6, b7, b8,  //PIN 18, 17, 16, 15, 14, 13, 12, 11
    input wire dir, //0 = Bx to Ax, 1 = Ax to Bx  PIN 1
    input wire ce_n //0 = all active, 1 = disable PIN 19
);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c1 (a1, b1, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c2 (a2, b2, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c3 (a3, b3, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c4 (a4, b4, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c5 (a5, b5, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c6 (a6, b6, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c7 (a7, b7, dir, ce_n);
    sn74ls245_ch #(T_PLH, T_PHL, T_PZL, T_PZH, T_PLZ, T_PHZ) c8 (a8, b8, dir, ce_n);
endmodule
`default_nettype wire

