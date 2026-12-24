//tên chip SN74LS00, phiên b?n datasheetCopyright © 2026, Texas Instruments Incorporated - Last updated 10/2025
//chân GND = 7, VCC = 14 (không có port)
`timescale 1ns/1ps
`default_nettype none

module sn74ls00 #(parameter T_PLH = 0, T_PHL = 0)(
input wire a1, //pin 1
input wire a2, //pin 4
input wire a3, //pin 10
input wire a4, //pin 13
input wire b1, //pin  2
input wire b2, //pin 5
input wire b3, //pin 9
input wire b4, //pin 12
output wire y1, //pin 3
output wire y2, //pin 6
output wire y3, //pin 8
output wire y4 //pin 11
);

nand #(T_PLH, T_PHL) g1(y1, a1, b1);
nand #(T_PLH, T_PHL) g2(y2, a2, b2);
nand #(T_PLH, T_PHL) g3(y3, a3, b3);
nand #(T_PLH, T_PHL) g4(y4, a4, b4);
endmodule
`default_nettype wire