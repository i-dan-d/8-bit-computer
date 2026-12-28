`timescale 1ns/1ps
`default_nettype none
module sn74ls157 #(
    parameter T_PLH = 0,
    parameter T_PHL = 0,
    parameter T_PLH_DATA = T_PLH,
    parameter T_PHL_DATA = T_PHL,
    parameter T_PLH_STROBE = T_PLH,
    parameter T_PHL_STROBE = T_PHL,
    parameter T_PLH_SELECT = T_PLH,
    parameter T_PHL_SELECT = T_PHL
) (
    input wire e_n,                 //PIN 15
    input wire s, // 0 = a, 1 = b   //PIN 1
    input wire a1, a2, a3, a4,      //PIN 2, 5, 11, 14
    input wire b1, b2, b3, b4,      //PIN 3, 6, 10, 13
    output wire za, zb, zc, zd      //PIN 4, 7, 9, 12
);
    reg [3:0] z_int;

    function [3:0] data_to_logic;
        input [3:0] data;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                if (data[bit_index] === 1'bz)
                    data_to_logic[bit_index] = 1'bx;
                else
                    data_to_logic[bit_index] = data[bit_index];
            end
        end
    endfunction

    always @(*) begin
        if(e_n) z_int <= 4'b0000;
        else if(!e_n)
            z_int <= (!s) ? data_to_logic({a4, a3, a2, a1})
                          : data_to_logic({b4, b3, b2, b1});
        else z_int <= 4'bxxxx;
    end
    assign {zd, zc, zb, za} = z_int;

    specify
        (a1, a2, a3, a4, b1, b2, b3, b4 *> zd, zc, zb, za) =
            (T_PLH_DATA, T_PHL_DATA);
        (e_n *> zd, zc, zb, za) = (T_PLH_STROBE, T_PHL_STROBE);
        (s *> zd, zc, zb, za) = (T_PLH_SELECT, T_PHL_SELECT);
    endspecify

endmodule
`default_nettype wire
