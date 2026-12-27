`timescale 1ps/1ps
`default_nettype none
module sn74ls157 #(
    parameter T_PLH = 0, T_PHL = 0
) (
    input wire e_n,                 //PIN 15
    input wire s, // 0 = a, 1 = b   //PIN 1
    input wire a1, a2, a3, a4,      //PIN 2, 5, 11, 14
    input wire b1, b2, b3, b4,      //PIN 3, 6, 10, 13
    output wire za, zb, zc, zd      //PIN 4, 7, 9, 12
);
    reg [3:0] z_int;
    always @(*) begin
        if(e_n) z_int <= 4'b0000;
        else if(!e_n) z_int <= (!s) ? {a4, a3, a2, a1} : {b4, b3, b2, b1};
        else z_int <= 4'bxxxx;
    end
    assign #(T_PLH, T_PHL) {zd, zc, zb, za} = z_int;

endmodule
`default_nettype wire
