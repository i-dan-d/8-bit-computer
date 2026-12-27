`timescale 1ps/1ps
`default_nettype none
module sn74ls157 #(
    parameter T_PLH = 0, T_PHL = 0
) (
    input wire e_n,
    input wire s, // 0 = a, 1 = b
    input wire a1, a2, a3, a4,
    input wire b1, b2, b3, b4,
    output wire za, zb, zc, zd
);
    reg [3:0] z_int;
    always @(*) begin
        if(e_n) z_int = 4'b0000;
        else if(!e_n) z_int = (!s) ? {a4, a3, a2, a1} : {b4, b3, b2, b1};
        else z_int = 4'bxxxx;
    end
    assign #(T_PLH, T_PHL) {zd, zc, zb, za} = z_int;

endmodule
`default_nettype wire
