`timescale 1ns/1ps
`default_nettype none

// ---- Mot kenh (1 bit) ------------------------------------------------------
module sn74ls273 #(
    parameter T_PLH = 0, T_PHL = 0,
    parameter T_PHL_CLR = 0
) (
    input wire d1, d2, d3, d4, d5, d6, d7, d8,  //PIN 3, 4, 7, 8, 13, 14, 17, 18
    input wire cp_clk,                          //PIN 11
    input wire mr_n,                            //PIN 1
    output wire q1, q2, q3, q4, q5, q6, q7, q8  //PIN 2, 5, 6, 9, 12, 15, 16, 19
);
    reg [7:0] q_int;
    time t_fall_sel;
    always @(posedge cp_clk or negedge mr_n) begin
        if(!mr_n)begin
            t_fall_sel <= T_PHL_CLR;
            q_int = 8'b0000_0000;
        end else begin
            t_fall_sel = T_PHL;
            q_int = normalize_data({d8, d7, d6, d5, d4, d3, d2, d1});
        end
    end

    assign #(T_PLH, t_fall_sel) {q8, q7, q6, q5, q4, q3, q2, q1} = q_int;

    function [7:0] normalize_data;
        input [7:0] data_in;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                case (data_in[bit_index])
                    1'b0, 1'b1: normalize_data[bit_index] = data_in[bit_index];
                    default: normalize_data[bit_index] = 1'bx;
                endcase
            end
        end
    endfunction
endmodule
`default_nettype wire