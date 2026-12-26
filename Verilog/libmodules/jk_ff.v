`timescale  1ns/1ps
`default_nettype none
module jk_ff #(parameter T_PLH = 0, T_PHL = 0) (
    input wire J,
    input wire C,
    input wire K,
    input wire S_n,
    input wire R_n,
    output wire Q,
    output wire Q_n
);
    reg q_int, q_n_int;
    always @(negedge C or negedge S_n or negedge R_n) begin
        if(~(S_n) && ~(R_n))begin
            q_int   <= 1'bx;
            q_n_int <= 1'bx;
        end else if(~(S_n)) begin
            q_int   <= 1'b1;
            q_n_int <= 1'b0;
        end else if(~(R_n)) begin
            q_int   <= 1'b0;
            q_n_int <= 1'b1;
        end else if(~(J) && ~(K)) begin
            q_int   <= Q;
            q_n_int <= Q_n;
        end else if(~(K)) begin
            q_int   <= 1'b1;
            q_n_int <= 1'b0;
        end else if(~(J)) begin
            q_int   <= 1'b0;
            q_n_int <= 1'b1;
        end else begin
            q_int   <= ~Q;
            q_n_int <= ~Q_n;
        end
    end
    assign #(T_PLH, T_PHL) Q = q_int;
    assign #(T_PLH, T_PHL) Q_n = q_n_int;
endmodule
`default_nettype wire