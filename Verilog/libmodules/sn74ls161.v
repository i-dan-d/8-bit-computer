`timescale 1ns/1ps
`default_nettype none

module sn74ls161 #(
    parameter T_PLH = 0, T_PHL = 0,
    parameter T_CP_Q_PLH = T_PLH, T_CP_Q_PHL = T_PHL,
    parameter T_CP_TC_PLH = T_PLH, T_CP_TC_PHL = T_PHL,
    parameter T_CET_TC_PLH = T_PLH, T_CET_TC_PHL = T_PHL,
    parameter T_MR_Q_PHL = T_PHL
) (
    input  wire mr_n,           //PIN 1
    input  wire cp_clk,         //PIN 2
    input  wire cet,            //PIN 10
    input  wire cep,            //PIN 7
    input  wire pe_n,           //PIN 9
    input  wire d1, d2, d3, d4, //PIN 3, 4, 5, 6
    output wire q1, q2, q3, q4, //PIN 14, 13, 12, 11
    output reg  tc              //PIN 15
);
    reg [3:0] q_int;
    reg [3:0] q_out;

    always @(posedge cp_clk or negedge mr_n) begin
        if (mr_n === 1'b0) begin
            q_int <= 4'b0000;
            schedule_q(4'b0000, T_MR_Q_PHL, T_MR_Q_PHL);
            schedule_tc(1'b0, T_MR_Q_PHL, T_MR_Q_PHL);
        end else if (pe_n === 1'b0) begin
            q_int <= normalize_data({d4, d3, d2, d1});
            schedule_q(normalize_data({d4, d3, d2, d1}),
                       T_CP_Q_PLH, T_CP_Q_PHL);
            schedule_tc(cet & (&normalize_data({d4, d3, d2, d1})),
                        T_CP_TC_PLH, T_CP_TC_PHL);
        end else if (mr_n === 1'b1 && pe_n === 1'b1 &&
                     cet === 1'b1 && cep === 1'b1) begin
            q_int <= q_int + 1'b1;
            schedule_q(q_int + 1'b1, T_CP_Q_PLH, T_CP_Q_PHL);
            schedule_tc(cet & (&(q_int + 1'b1)),
                        T_CP_TC_PLH, T_CP_TC_PHL);
        end
    end

    always @(cet) begin
        schedule_tc(cet & (&q_int), T_CET_TC_PLH, T_CET_TC_PHL);
    end

    assign q1 = q_out[0];
    assign q2 = q_out[1];
    assign q3 = q_out[2];
    assign q4 = q_out[3];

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

    task schedule_q;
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

    task schedule_tc;
        input next_tc;
        input integer rise_delay;
        input integer fall_delay;
        begin
            case (next_tc)
                1'b0: tc <= #(fall_delay) 1'b0;
                1'b1: tc <= #(rise_delay) 1'b1;
                default: tc <= #(fall_delay) next_tc;
            endcase
        end
    endtask
endmodule
`default_nettype wire
