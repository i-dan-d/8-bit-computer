`timescale 1ps/1ps
`default_nettype none

module sn74ls173 #(
    parameter T_PLH = 0, T_PHL = 0
) (
    input wire mr,              //PIN 15
    input wire cp_clk,          //PIN 7
    input wire e1_n, e2_n,      //PIN 9, 10
    input wire oe1_n, oe2_n,    //PIN 1, 2
    input wire d1, d2, d3, d4,  //PIN 14, 13, 12, 11
    output wire q1, q2, q3, q4  //PIN 3, 4, 5, 6
);
    reg [3:0] q_int;
    always @(posedge cp_clk or posedge mr)begin
        if(mr) q_int <= 4'b0000;
        else if(!e1_n && !e2_n) q_int <= {d4, d3, d2, d1};
    end
    assign #(T_PLH, T_PHL) {q4, q3, q2, q1} = (!oe1_n && !oe2_n) ? q_int : (4'bzzzz);

endmodule
`default_nettype wire

