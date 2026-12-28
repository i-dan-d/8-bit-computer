`timescale 1ns/1ps
`default_nettype none
module cy62256ll_70pc #(
    parameter  T_RC=0,      //Read Cycle Time
                T_AA=0,     //Address to Data Valid
                T_OHA=0,    //Data Hold from Address Change
                T_ACE=0,    //CE_n LOW to Data Valid
                T_DOE=0,    //OE_n LOW to Data Valid
                T_LZOE=0,   //OE_n LOW to Low-Z
                T_HZOE=0,   //OE_n HIGH to High-Z
                T_LZCE=0,   //CE_n LOW to Low-Z
                T_HZCE=0,   //CE_n HIGH to High-Z
                T_PU=0,     //CE_n LOW to Power-up
                T_PD=0,     //CE_n HIGH to Power-down
    parameter  T_WC=0,      //Write Cycle Time
                T_SCE=0,    //CE_n LOW to Write End
                T_AW=0,     //Address Set-up to Write End
                T_HA=0,     //Address Hold from Write End
                T_SA=0,     //Address Set-up to Write Start
                T_PWE=0,    //WE_n Pulse Width
                T_SD=0,     //Data Set-up to Write End
                T_HD=0,     //Data Hold from Write End
                T_HZWE=0,   //WE_n LOW to High-Z
                T_LZWE=0    //WE_n HIGH to Low-Z
)(
    input wire a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15,
                //PIN 21, 23, 24, 25, 26, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10
    inout wire q1, q2, q3, q4, q5, q6, q7, q8,  //PIN 11, 12, 13, 15, 16, 17, 18, 19
    input wire cs_n,                            //PIN 20
    input wire oe_n,                            //PIN 22
    input wire we_n                             //PIN 27
);
    reg [7:0] mem [0:32_767];
    wire [14:0] addr;

    assign addr = {a15, a14, a13, a12, a11, a10, a9, a8, a7, a6, a5, a4, a3, a2, a1};
    assign {q8, q7, q6, q5, q4, q3, q2, q1} = (we_n && !cs_n && !oe_n) ? mem[addr] : 8'bzzzz_zzzz;
    
    always @(*) begin
        if(!cs_n && !we_n) mem[addr] = {q8, q7, q6, q5, q4, q3, q2, q1};
    end
    specify
        (a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15 *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_AA);
        (cs_n *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_ACE, T_ACE, T_HZCE);
        (oe_n *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_DOE, T_DOE, T_HZOE);
        (we_n *> q1, q2, q3, q4, q5, q6, q7, q8) =
            (T_LZWE, T_LZWE, T_HZWE, T_LZWE, T_HZWE, T_LZWE);
    endspecify
endmodule
`default_nettype wire

