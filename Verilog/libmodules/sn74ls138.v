`timescale 1ns/1ps
`default_nettype none

module sn74ls138 #(
    parameter T_PLH = 0,
    parameter T_PHL = 0,
    parameter T_PLH_SEL2 = T_PLH,
    parameter T_PHL_SEL2 = T_PHL,
    parameter T_PLH_SEL3 = T_PLH,
    parameter T_PHL_SEL3 = T_PHL,
    parameter T_PLH_EN2 = T_PLH,
    parameter T_PHL_EN2 = T_PHL,
    parameter T_PLH_EN3 = T_PLH,
    parameter T_PHL_EN3 = T_PHL
) (
    input  wire a1, a2, a3, //PIN 1, 2, 3
    input  wire e3,         //PIN 6
    input  wire e_n1, e_n2, //PIN 4, 5
    output wire o_n1, o_n2, o_n3, o_n4, o_n5, o_n6, o_n7, o_n8 //PIN 15, 14, 13, 12, 11, 10, 9, 7
);

    reg [7:0] o_n_int;

    always @(*) begin
        // Chip is enabled only when e3 is HIGH, e_n1 is LOW, and e_n2 is LOW
        if (e3 && !e_n1 && !e_n2) begin
            o_n_int <= ~(8'b0000_0001 << {a3, a2, a1});
        end else begin
            // All active-low outputs HIGH when disabled
            o_n_int <= 8'b1111_1111;
        end
    end
    assign {o_n8, o_n7, o_n6, o_n5, o_n4, o_n3, o_n2, o_n1} = o_n_int;

    specify
        (a1, a2 *> o_n8, o_n7, o_n6, o_n5, o_n4, o_n3, o_n2, o_n1) =
            (T_PLH_SEL2, T_PHL_SEL2);
        (a3 *> o_n8, o_n7, o_n6, o_n5, o_n4, o_n3, o_n2, o_n1) =
            (T_PLH_SEL3, T_PHL_SEL3);
        (e3 *> o_n8, o_n7, o_n6, o_n5, o_n4, o_n3, o_n2, o_n1) =
            (T_PLH_EN2, T_PHL_EN2);
        (e_n1, e_n2 *> o_n8, o_n7, o_n6, o_n5, o_n4, o_n3, o_n2, o_n1) =
            (T_PLH_EN3, T_PHL_EN3);
    endspecify
endmodule

`default_nettype wire
