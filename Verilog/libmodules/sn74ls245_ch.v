`timescale 1ns/1ps
`default_nettype none

// ---- Mot kenh (1 bit) ------------------------------------------------------
module sn74ls245_ch #(
    parameter T_PLH = 0, T_PHL = 0,
    parameter T_PZL = 0, T_PZH = 0,
    parameter T_PLZ = 0, T_PHZ = 0
) (
    inout wire a,
    inout wire b,
    input wire dir,      // 1 = A -> B, 0 = B -> A
    input wire ce_n      // 0 = cho phep, 1 = cach ly (Z)
);
    wire u_a2b = dir & !ce_n;
    wire u_b2a = !dir & !ce_n;
    bufif1 (b, a, u_a2b);
    bufif1 (a, b, u_b2a);

    specify
        (a => b) = (T_PLH, T_PHL, T_PLZ, T_PZH, T_PHZ, T_PZL);
        (b => a) = (T_PLH, T_PHL, T_PLZ, T_PZH, T_PHZ, T_PZL);
        // Thu tu 6 gia tri: 0->1, 1->0, 0->Z, Z->1, 1->Z, Z->0.
        // Hai gia tri dau khong xay ra chi do OE nen dat bang T_PLH, T_PHL.
        (dir, ce_n *> a) = (T_PLH, T_PHL, T_PLZ, T_PZH, T_PHZ, T_PZL);
        (dir, ce_n *> b) = (T_PLH, T_PHL, T_PLZ, T_PZH, T_PHZ, T_PZL);
    endspecify
endmodule