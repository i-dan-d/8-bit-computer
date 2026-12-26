`timescale  1ns/1ps
`default_nettype none
module sn74ls76 #(parameter T_PHL = 0, T_PLH = 0) (
    input wire J1, J2,
    input wire C1, C2,
    input wire K1, K2,
    input wire S_n1, S_n2,
    input wire R_n1, R_n2,
    output wire Q1, Q2,
    output wire Q_n1, Q_n2
);
    always @(C1 === 1'bx) begin
        if(~(S_n1 && S_n2) && (R_n1 && R_n2) && (J1===1'bx && J2===1'bx ) && (K1===1'bx  && K2===1'bx ))begin
            Q1 <= 1'b1;
            Q_n1 <= 1'b0;
            Q2 <=  1'b1;
            Q_n2 <= 1'b0;
        end else if((S_n1 && S_n2) && ~(R_n1 && R_n2) && (J1===1'bx && J2===1'bx ) && (K1===1'bx  && K2===1'bx ))begin
            Q1 <= 1'b0;
            Q_n1 <= 1'b1;
            Q2 <=  1'b0;
            Q_n2 <= 1'b1;
        end else if(~(S_n1 && S_n2) && ~(R_n1 && R_n2) && (J1===1'bx && J2===1'bx ) && (K1===1'bx  && K2===1'bx ))begin
            Q1 <= 1'bx;
            Q_n1 <= 1'bx;
            Q2 <=  1'bx;
            Q_n2 <= 1'bx;
        end
    end
    always @(negedge C1) begin
        if((S_n1 && S_n2) && (R_n1 && R_n2) && ~(J1 && J2) && ~(K1 && K2))begin
            Q1 <= Q1;
            Q_n1 <= Q_n1;
            Q2 <= Q2;
            Q_n2 <= Q_n2;
        end else if((S_n1 && S_n2) && (R_n1 && R_n2) && (J1 && J2) && ~(K1 && K2))begin
            Q1 <= 1'b1;
            Q_n1 <= 1'b0;
            Q2 <= 1'b1;
            Q_n2 <= 1'b0;
        end else if((S_n1 && S_n2) && (R_n1 && R_n2) && ~(J1 && J2) && (K1 && K2))begin
            Q1 <= 1'b0;
            Q_n1 <= 1'b1;
            Q2 <= 1'b0;
            Q_n2 <= 1'b1;
        end else if((S_n1 && S_n2) && (R_n1 && R_n2) && (J1 && J2) && (K1 && K2))begin
            Q1 <= C1;
            Q_n1 <= C1;
            Q2 <= C2;
            Q_n2 <= C2;
        end
    end
    // always @(C1 === 1'b0) begin 
    //     if((S_n1 && S_n2) && (R_n1 && R_n2) && (J1===1'bx && J2===1'bx ) && (K1===1'bx  && K2===1'bx )) begin
    //         Q1 <= Q1;
    //         Q_n1 <= Q_n1;
    //         Q2 <= Q2;
    //         Q_n2 <= Q_n2;
    //     end
    // end

endmodule
`default_nettype wire