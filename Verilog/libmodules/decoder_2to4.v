`timescale 1ns/1ps
`default_nettype none
module decoder_2to4 #(
    parameter T_PLH = 0,
    parameter T_PHL = 0,
    parameter T_PLH_SEL2 = T_PLH,
    parameter T_PHL_SEL2 = T_PHL,
    parameter T_PLH_SEL3 = T_PLH,
    parameter T_PHL_SEL3 = T_PHL,
    parameter T_PLH_EN2 = T_PLH,
    parameter T_PHL_EN2 = T_PHL
)(
    input wire a,
    input wire b,
    input wire e_n,
    output wire o1, o2, o3, o4
    //o* Active-low outputs
);
    reg [3:0] o_int;
    always @(*) begin
        if(!(e_n)) o_int <= ~(4'b0001 << {b, a});
        else o_int <= 4'b1111;
    end
    assign {o4, o3, o2, o1} = o_int;

    specify
        (a *> o4, o3, o2, o1) = (T_PLH_SEL2, T_PHL_SEL2);
        (b *> o4, o3, o2, o1) = (T_PLH_SEL3, T_PHL_SEL3);
        (e_n *> o4, o3, o2, o1) = (T_PLH_EN2, T_PHL_EN2);
    endspecify
endmodule
`default_nettype wire 
