`timescale 1ns/1ps
`default_nettype none

module sn74ls173 #(
    parameter T_PLH = 0, T_PHL = 0,
    parameter T_CP_Q_PLH = T_PLH, T_CP_Q_PHL = T_PHL,
    parameter T_CLR_Q_PHL = T_PHL,
    parameter T_PZH = T_PLH, T_PZL = T_PHL,
    parameter T_PHZ = T_PHL, T_PLZ = T_PHL
) (
    input wire mr,              //PIN 15
    input wire cp_clk,          //PIN 7
    input wire e1_n, e2_n,      //PIN 9, 10
    input wire oe1_n, oe2_n,    //PIN 1, 2
    input wire d1, d2, d3, d4,  //PIN 14, 13, 12, 11
    output wire q1, q2, q3, q4  //PIN 3, 4, 5, 6
);
    reg [3:0] q_int;
    reg [3:0] q_out;

    always @(posedge cp_clk or posedge mr) begin
        if (mr === 1'b1) begin
            q_int <= 4'b0000;
            if (oe1_n === 1'b0 && oe2_n === 1'b0)
                schedule_data(4'b0000, T_CLR_Q_PHL, T_CLR_Q_PHL);
        end else if (e1_n === 1'b0 && e2_n === 1'b0) begin
            q_int <= normalize_data({d4, d3, d2, d1});
            if (oe1_n === 1'b0 && oe2_n === 1'b0)
                schedule_data(normalize_data({d4, d3, d2, d1}),
                              T_CP_Q_PLH, T_CP_Q_PHL);
        end
    end

    always @(oe1_n or oe2_n) begin
        if (oe1_n === 1'b0 && oe2_n === 1'b0)
            schedule_enable(q_int);
        else
            schedule_disable;
    end

    assign {q4, q3, q2, q1} = q_out;

    function [3:0] normalize_data;
        input [3:0] data_in;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                case (data_in[bit_index])
                    1'b0, 1'b1: normalize_data[bit_index] = data_in[bit_index];
                    default: normalize_data[bit_index] = 1'bx;
                endcase
            end
        end
    endfunction

    task schedule_data;
        input [3:0] next_q;
        input integer rise_delay;
        input integer fall_delay;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                case (next_q[bit_index])
                    1'b0: q_out[bit_index] <= #(fall_delay) 1'b0;
                    1'b1: q_out[bit_index] <= #(rise_delay) 1'b1;
                    default: q_out[bit_index] <= #(fall_delay) next_q[bit_index];
                endcase
            end
        end
    endtask

    task schedule_enable;
        input [3:0] next_q;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                case (next_q[bit_index])
                    1'b0: q_out[bit_index] <= #(T_PZL) 1'b0;
                    1'b1: q_out[bit_index] <= #(T_PZH) 1'b1;
                    default: q_out[bit_index] <= #(T_PZH) next_q[bit_index];
                endcase
            end
        end
    endtask

    task schedule_disable;
        integer bit_index;
        begin
            for (bit_index = 0; bit_index < 4; bit_index = bit_index + 1) begin
                case (q_out[bit_index])
                    1'b0: q_out[bit_index] <= #(T_PLZ) 1'bz;
                    1'b1: q_out[bit_index] <= #(T_PHZ) 1'bz;
                    default: q_out[bit_index] <= #(T_PLZ) 1'bz;
                endcase
            end
        end
    endtask
endmodule
`default_nettype wire

