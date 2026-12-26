`timescale 1ns/1ps
`default_nettype none
module sn74ls02 #(parameter T_PHL=0, T_PLH=0) (
	input wire a1, a2, a3, a4, //pin 2, 5, 8, 11
	input wire b1, b2, b3, b4, //pin 3, 6, 9, 12
	output wire y1, y2, y3, y4 //pin 1, 4, 10, 13
);

	nor #(T_PHL, T_PLH) g1(y1, a1, b1);
	nor #(T_PHL, T_PLH) g2(y2, a2, b2);
	nor #(T_PHL, T_PLH) g3(y3, a3, b3);
	nor #(T_PHL, T_PLH) g4(y4, a4, b4);
endmodule
`default_nettype wire
