`timescale 1ns/1ps
`default_nettype none

module at28c64_15 #(
    parameter T_ACC = 0,    // Address to Output Delay
              T_CE  = 0,    // CE_n to Output Delay
              T_OE  = 0,    // OE_n to Output Delay
              T_DF  = 0,    // CE_n or OE_n High to Output Float (High-Z)
              T_OH  = 0     // Output Hold from OE_n, CE_n or Address
)(
    inout wire q1, q2, q3, q4, q5, q6, q7, q8,  // PIN 11, 12, 13, 15, 16, 17, 18, 19
    input wire a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13,
                                                // PIN 10, 9, 8, 7, 6, 5, 4, 3, 25, 24, 21, 23, 2
    input wire we_n,                            // PIN 27
    input wire oe_n,                            // PIN 22
    input wire ce_n,                            // PIN 20
    input wire nc                               // PIN 1
);
    wire [12:0] addr;
    reg  [7:0]  rom [0:8191];

    assign addr = {a13, a12, a11, a10, a9, a8, a7, a6, a5, a4, a3, a2, a1};

    // Chế độ ĐỌC: chỉ lái bus khi ce_n=0, oe_n=0, we_n=1
    assign {q8, q7, q6, q5, q4, q3, q2, q1} = (we_n && !ce_n && !oe_n) ? rom[addr] : 8'bzzzz_zzzz;

    // Chế độ GHI: ghi khi ce_n=0, we_n=0, oe_n=1
    always @(*) begin
        if (!ce_n && !we_n && oe_n) begin
            rom[addr] = {q8, q7, q6, q5, q4, q3, q2, q1};
        end
    end

    // Khai báo trễ tín hiệu (Timing Delay)
    specify
        // Địa chỉ đổi -> Ngõ ra q đổi (rise, fall)
        (a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13 *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_ACC, T_ACC);

        // Định dạng 3 giá trị cho cổng 3 trạng thái: (t_rise, t_fall, t_to_Z)
        (ce_n *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_CE, T_CE, T_DF);
        (oe_n *> q1, q2, q3, q4, q5, q6, q7, q8) = (T_OE, T_OE, T_DF);
    endspecify

endmodule
`default_nettype wire