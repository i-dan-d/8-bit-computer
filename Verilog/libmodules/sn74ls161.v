`timescale 1ps/1ps
`default_nettype none

module sn74ls161 #(
    parameter T_PLH = 0, T_PHL = 0
) (
    input  wire mr_n,           //PIN 1
    input  wire cp_clk,         //PIN 2
    input  wire cet,            //PIN 10
    input  wire cep,            //PIN 7
    input  wire pe_n,           //PIN 9
    input  wire d1, d2, d3, d4, //PIN 3, 4, 5, 6
    output wire q1, q2, q3, q4, //PIN 14, 13, 12, 11
    output wire tc              //PIN 15
);
    reg [3:0] q_int;

    always @(posedge cp_clk or negedge mr_n) begin
        if (mr_n === 1'b0) begin
            q_int <= 4'b0000;               
        end else if (pe_n === 1'b0) begin
            q_int <= {d4, d3, d2, d1};      
        end else if (mr_n && pe_n && cet && cep) begin
            q_int <= q_int + 1'b1;         
        end
    end

    // Gán ngõ ra Q kèm trễ lan truyền
    assign #(T_PLH, T_PHL) {q4, q3, q2, q1} = q_int;

    // Ngõ ra báo tràn (Terminal Count): TC = Q1 & Q2 & Q3 & Q4 & CET
    assign #(T_PLH, T_PHL) tc = (&q_int) & cet;

endmodule
`default_nettype wire
