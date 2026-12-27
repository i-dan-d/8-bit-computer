`timescale 1ns/1ps
`default_nettype none
module decoder_2to4 #(
    parameter T_PLH =0, T_PHL = 0
)(
    input wire a,
    input wire b,
    input wire e_n,
    output wire o1, o2, o3, o4
    //o* Active-low outputs
);
    reg [3:0] o_int;
    always @(*) begin
        if(!(e_n)) o_int = ~(4'b0001 << {b, a});
        else o_int = 4'b1111;
    end
    assign #(.T_PLH(T_PLH), .T_PHL(T_PHL)) {o4, o3, o2, o1} = o_int;
endmodule
`default_nettype wire 
