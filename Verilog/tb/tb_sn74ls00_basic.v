`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls00_basic;
	reg [3:0] a, b;
	wire [3:0] y;

	integer checks, errors;

	reg [3:0] inv_in;
	wire [3:0] inv_y;

	reg [3:0] ta, tb; //instance cho timing delay test
	wire [3:0] ty;

	parameter VERBOSE = 1; //1 = in ca nhung lan test dung
	parameter TIMEOUT = 100000; //100000 ns
	parameter TPLH = 9;
	parameter TPHL = 10;

	localparam real EPS = 0.1; //do lech quanh moc thoi gian
	localparam STEP   = 1; 
	localparam SETTLE = TPLH + TPHL + 20; // cho tin hieu on dinh

	sn74ls00 dut(
		.a1(a[0]), .b1(b[0]), .y1(y[0]),
		.a2(a[1]), .b2(b[1]), .y2(y[1]),
		.a3(a[2]), .b3(b[2]), .y3(y[2]),
		.a4(a[3]), .b4(b[3]), .y4(y[3])
	);

	sn74ls00 dut_inv(
		.a1(inv_in[0]), .b1(inv_in[0]), .y1(inv_y[0]),
		.a2(inv_in[1]), .b2(inv_in[1]), .y2(inv_y[1]),
		.a3(inv_in[2]), .b3(inv_in[2]), .y3(inv_y[2]),
		.a4(inv_in[3]), .b4(inv_in[3]), .y4(inv_y[3])
	);

	sn74ls00 #(.T_PLH(TPLH), .T_PHL(TPHL)) dut_timing(
		.a1(ta[0]), .b1(tb[0]), .y1(ty[0]),
		.a2(ta[1]), .b2(tb[1]), .y2(ty[1]),
		.a3(ta[2]), .b3(tb[2]), .y3(ty[2]),
		.a4(ta[3]), .b4(tb[3]), .y4(ty[3])
	);

	function exp_nand;
		input va, vb;
		begin
			if(va === 0 || vb === 0) exp_nand = 		1'b1;
			else if (va === 1 && vb === 1) exp_nand = 	1'b0;
			else exp_nand = 				1'bx;
		end
	endfunction
	task check_bit;
		input [8*8:1] id;
		input integer gate;
		input         expv;
        	input         actv;
		begin 
			checks = checks + 1;
			if(actv !== expv) begin
				errors = errors + 1;
				$display("Fail | id = %s | check = %d | gate = %d | expv= %d | actv = %d", id, checks, gate, expv, actv);
			end
			else if (VERBOSE) $display("Ok | id = %s | check = %d | gate = %d | expv= %d | actv = %d", id, checks, gate, expv, actv);
		end
	endtask
	//L00-011 
	task t_exhaustive;
		input [8*8: 1] id;
		integer n, c, vectors, flag_faild;
		begin
			vectors = 0;
			for(n = 0; n < 256; n = n+1) begin
				vectors = vectors + 1;
				flag_faild = 0;
				{b, a} = n[7:0];
				#STEP;
			for(c = 0; c < 4; c = c+1) begin
				checks = checks + 1;
				if(y[c] !== exp_nand(a[c], b[c])) begin
					errors = errors + 1;
					flag_faild = flag_faild + 1;
					$display("| FAIL | id: %s | check: %d | errors: %d | actv: %d | expv: %d | time: %t |",
					id, checks, errors, y[c], exp_nand(a[c], b[c]), $time);
				end else if (VERBOSE) $display("| OK | id: %s | check: %d | time: %t |",
								id, checks, $time);			
			end
			if(flag_faild !== 0) vectors = vectors - 1;
			end
			$display("CHECK VECTOR: %d/256", vectors);
		end
		
	endtask

	// Truth table
	task t_truth_table;
		reg [3:0] tt;
		integer k, gg;
		begin
			tt = 4'b0111;
			for(gg = 0; gg < 4; gg = gg+1)
			for(k = 0; k < 4; k = k + 1) begin
				a = 4'b0; b = 4'b0; 
				a[gg] = k[1]; b[gg] = k[0];
				#STEP;
				check_bit("L00-010", gg+1, tt[k], y[gg]);
			end
		end
	endtask
	// Nand used like a not gate
	task t_nand_inv;
		input [8*8:1] id;
		integer n;
		begin
			for (n = 0; n < 16; n = n+1) begin
				checks = checks + 1;
				inv_in = n;
				#STEP;
				if (inv_y !== ~inv_in) begin
					errors = errors + 1;
					$display("| FAIL | %s | checks: %d | error: %d | inv_in: %b | inv_y: %b| time: %t |",
							id, checks, errors,inv_in, inv_y, $time);
				end else if(VERBOSE)$display("| OK | %s | checks: %d | time: %t |",
							id, checks, $time);
			end
			inv_in = 4'bx; #STEP;
			checks = checks + 1;
			if (inv_y !== ~inv_in) begin
				errors = errors + 1;
				$display("| FAIL | %s | checks: %d | error: %d | inv_in: %b | inv_y: %b| time: %t |",
					id, checks, errors,inv_in, inv_y, $time);
			end
		end
	endtask
	
	//Zero delay
	task t_zero_delay;
		input [8*8: 1] id;
		integer c;
		begin
			a = 4'b1111; b = 4'b1111; #STEP;
			a = 4'b0000; #0.001;
			for(c = 0; c < 4; c = c+1) begin
				checks = checks + 1;
				if(y[c] !== exp_nand(a[c], b[c])) begin
					errors = errors + 1;
					$display("| FAIL | id: %s | check: %d | errors: %d | actv: %d | expv: %d | time: %t |",
					id, checks, errors, y[c], exp_nand(a[c], b[c]), $time);
				end else if (VERBOSE) $display("| OK | id: %s | check: %d | time: %t |",
								id, checks, $time);			
			end
			a = 4'b1111; #0.001;
			for(c = 0; c < 4; c = c+1) begin
				checks = checks + 1;
				if(y[c] !== exp_nand(a[c], b[c])) begin
					errors = errors + 1;
					$display("| FAIL | id: %s | check: %d | errors: %d | actv: %d | expv: %d | time: %t |",
					id, checks, errors, y[c], exp_nand(a[c], b[c]), $time);
				end else if (VERBOSE) $display("| OK | id: %s | check: %d | time: %t |",
								id, checks, $time);			
			end
		end
	endtask
	task t_timing;
		integer gg;
        	begin
            		for (gg = 0; gg < 4; gg = gg + 1) begin
                		ta = 4'b0000; tb = 4'b0000;
                		ta[gg] = 1'b0; tb[gg] = 1'b1;           // y[gg] = 1
                		#(SETTLE);
                		check_bit("L00-040", gg+1, 1'b1, ty[gg]);
               		 	ta[gg] = 1'b1;                          // y[gg] bat dau xuong 0
                		#(TPHL - EPS);
                		check_bit("L00-040", gg+1, 1'b1, ty[gg]);   // chua doi
                		#(2*EPS);
                		check_bit("L00-040", gg+1, 1'b0, ty[gg]);   // da doi
            		end
			for (gg = 0; gg < 4; gg = gg + 1) begin
                		ta = 4'b0000; tb = 4'b0000;
                		ta[gg] = 1'b1; tb[gg] = 1'b1;           // y[gg] = 0
                		#(SETTLE);
                		check_bit("L00-040", gg+1, 1'b0, ty[gg]);
               		 	ta[gg] = 1'b0;                          // y[gg] bat dau len 1
                		#(TPLH - EPS);
                		check_bit("L00-040", gg+1, 1'b0, ty[gg]);   // chua doi
                		#(2*EPS);
                		check_bit("L00-040", gg+1, 1'b1, ty[gg]);   // da doi
            		end
        	end
	endtask 

	task t_narrow_pulse;
        integer gg;
        begin
            for (gg = 0; gg < 4; gg = gg + 1) begin
                ta = 4'b0000; tb = 4'b0000;
                ta[gg] = 1'b1; tb[gg] = 1'b1;           // y[gg] = 0
                #(SETTLE);
                ta[gg] = 1'b0;                          // xung thap, rong TPLH/2
                #(TPLH / 2.0);
                ta[gg] = 1'b1;
                #(2 * (TPLH + TPHL));
                check_bit("L00-040", gg+1, 1'b0, ty[gg]);
            end
        end
    endtask
	initial begin
		checks = 0; errors = 0;
        	#STEP;
		t_truth_table;
		t_exhaustive("L00-011");
		t_nand_inv("L00-050");
		t_zero_delay("L00-030");
		t_timing;
		t_narrow_pulse;
		if(errors == 0) $display("Pass sn74ls00 model| Checks = %d | Errors = 0", checks);
		else $display("Fail sn74ls00 model| Checks = %d | Errors = %d", checks, errors);
		$finish;
	end
	initial begin
		#(TIMEOUT);
		$display("SN74LS00: TIMEOUT!");
		$finish;
	end
endmodule
`default_nettype wire