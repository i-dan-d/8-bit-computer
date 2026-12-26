`timescale 1ns/1ps
`default_nettype none

module tb_sn74ls02;
	reg [3:0] a, b;
	wire [3:0] y;

	reg [3:0] inv_in;
	wire [3:0] inv_y;

	reg [3:0] ta, tb;
	wire [3:0] ty;
	
	// tham so
	parameter TIMEOUT = 100000;
	parameter VERBOSE = 0; //1 = in cac check ok
	parameter TPHL = 10; //tPHL typ 10 ns, max 15 ns 
	parameter TPLH = 10; //tPLH typ 10 ns, max 15 ns 
	// parameter TP = 0; //0 = typical | 1 = max
	

	localparam STEP   = 1;                     // ns, cho truoc khi kiem tra (zero-delay)
    localparam real EPS = 0.1;                 // ns, do lech quanh moc thoi gian
    localparam SETTLE = TPLH + TPHL + 20;      // ns, cho tin hieu on dinh (timing)

	integer checks, errors, vectors_exh;
	sn74ls02 dut(
		.a1(a[0]), .b1(b[0]), .y1(y[0]),
		.a2(a[1]), .b2(b[1]), .y2(y[1]),
		.a3(a[2]), .b3(b[2]), .y3(y[2]),
		.a4(a[3]), .b4(b[3]), .y4(y[3])
);
	sn74ls02 dut_inv(
		.a1(inv_in[0]), .b1(inv_in[0]), .y1(inv_y[0]),
		.a2(inv_in[1]), .b2(inv_in[1]), .y2(inv_y[1]),
		.a3(inv_in[2]), .b3(inv_in[2]), .y3(inv_y[2]),
		.a4(inv_in[3]), .b4(inv_in[3]), .y4(inv_y[3])
	);
	sn74ls02 #(.T_PHL(TPHL), .T_PLH(TPLH)) dut_t(
		.a1(ta[0]), .b1(tb[0]), .y1(ty[0]),
		.a2(ta[1]), .b2(tb[1]), .y2(ty[1]),
		.a3(ta[2]), .b3(tb[2]), .y3(ty[2]),
		.a4(ta[3]), .b4(tb[3]), .y4(ty[3])
	);
	function exp_nor;
	input va, vb;
	begin
		if(va === 1 || vb === 1) exp_nor = 1'b0;
		else if(va === 0 && vb === 0) exp_nor = 1'b1;
		else exp_nor = 1'bx;
	end
	endfunction
	task check_bit;
		input [8*8:1] id;
		input integer g;
		input exp_v, act_v;
		begin
			checks = checks + 1;
			if(exp_v !== act_v) begin	
				errors = errors + 1;
				$display("| FAIL | id: %0s | check: %d | error: %d | a: %b | b: %b | gate: %d | exp: %b | act: %b | %t |",
									id, checks, errors, a[g-1], b[g-1] , g, exp_v, act_v, $time);
			end else if(VERBOSE)$display("| OK | id: %0s | check: %d | %t |",
									id, checks, $time);
		end
	endtask
	task check_vec;
		input [8*8:1] id;
		input t_exh;
		integer g, c;
		integer flag_bad;
		begin
			flag_bad = 0;
			for(g = 0; g < 4; g = g + 1) begin
				checks = checks + 1;
				if(y[g] !== exp_nor(a[g], b[g])) begin
					errors = errors + 1;
					flag_bad = 1;
					$display("| FAIL | id: %0s | check: %d | error: %d | a: %b | b: %b | exp: %b | act: %b | %t |",
										id, checks, errors, a[g], b[g], exp_nor(a[g], b[g]), y[g], $time);
				end else if(VERBOSE) $display("| OK | id: %0s | check: %d | %t |",
										id, checks, $time);
			end
			if(flag_bad && t_exh) vectors_exh = vectors_exh - 1;
		end
	endtask
	task check_xz_print;
		input [8*8:1] id;
		input integer g;
		begin
			checks = checks + 1;
			if(y[g] !== exp_nor(a[g], b[g])) begin
				errors = errors + 1;
				$display("| FAIL | id: %0s | check: %d | error: %d | a: %b | b: %b | exp: %b | act: %b | %t |",
									id, checks, errors,a[g], b[g], exp_nor(a[g], b[g]), y[g], $time);
			end else if(VERBOSE) $display("| OK | id: %0s | check: %d | %t |",
									id, checks, $time);
		end
	endtask
	task check_xz_propagation_and_masking;
		input [8*8:1] id;
		input integer g;
		begin
			a = 4'b0000; b = 4'b0000;
			//(1,x), (x,1), (1,z), (z,1) cho Y = 0
			a[g] = 1'b1;b[g] = 1'bx; #STEP; check_xz_print(id, g);
			a[g] = 1'bx;b[g] = 1'b1; #STEP; check_xz_print(id, g);
			a[g] = 1'b1;b[g] = 1'bz; #STEP; check_xz_print(id, g);
			a[g] = 1'bz;b[g] = 1'b1; #STEP; check_xz_print(id, g);
			//(0,x), (x,0), (x,x), (0,z), (z,0), (z,z) cho Y = x
			a[g] = 1'b0;b[g] = 1'bx; #STEP; check_xz_print(id, g);
			a[g] = 1'bx;b[g] = 1'b0; #STEP; check_xz_print(id, g);
			a[g] = 1'bx;b[g] = 1'bx; #STEP; check_xz_print(id, g);
			a[g] = 1'b0;b[g] = 1'bz; #STEP; check_xz_print(id, g);
			a[g] = 1'bz;b[g] = 1'b0; #STEP; check_xz_print(id, g);
			a[g] = 1'bz;b[g] = 1'bz; #STEP; check_xz_print(id, g);
		end
			
	endtask
	task check_inv;
		input [8*8:1] id;
		input integer exp_inv;
		begin
			checks = checks + 1;
			if(exp_inv[3:0] !== inv_y) begin
				errors = errors + 1;
				$display("| FAIL | %0s | check: %d | error: %d | exp_inv: %b | act_inv: %b | t: %0t |",
									id, checks, errors, exp_inv[3:0], inv_y, $time);
			end else if(VERBOSE) $display("| OK | %0s | check: %d | t: %0t |",
									id, checks, $time);
		end
		
	endtask
	task t_truth_table;
		input [8*8:1] id;
		integer g, c;
		reg [3:0] tt;
		begin
			tt = 4'b0001;
			for(g = 0; g < 4; g = g + 1)
			for(c = 0; c < 4; c = c + 1) begin
				a = 4'b0000; b = 4'b0000; 
				a[g] = c[1]; b[g] = c[0];
				#STEP;
				check_bit(id, g+1, tt[c], y[g]);
			end
		end
	endtask
	task t_exhaustive;
		input [8*8:1] id;
		integer exh;
		begin
			vectors_exh = 0;
			for(exh = 0; exh < 256; exh = exh + 1) begin
				vectors_exh = vectors_exh + 1;
				{b, a} = exh[7:0];
				#STEP;
				check_vec(id, 1);
			end
			$display("Log Exhaustive: %d/256", vectors_exh);
		end
	endtask
	task t_xz_propagation_and_masking;
		input [8*8:1] id;
		integer g;
		for(g = 0; g < 4; g = g + 1) check_xz_propagation_and_masking(id, g);

	endtask
	task t_zero_delay;
		input [8*8:1] id;
		begin
			a = 4'b0000; b = 4'b0000; #STEP; // y = 1
			a = 4'b1111;              #0.001; // y = 0
			check_vec(id, 0);
			a = 4'b0000;              #0.001; // y = 1
			check_vec(id, 0);
		end
	endtask
	task t_inv;
		input [8*8:1] id;
		integer g;
		begin
			for(g = 0; g < 16; g = g + 1) begin
				inv_in = g[3:0];
				#STEP;
				check_inv(id, ~(inv_in[3:0]));
			end
			inv_in = 4'bx; #STEP;
			check_inv(id, ~(inv_in[3:0]));
		end
	endtask
	task t_PHL;
		input [8*8:1] id;
		integer g;
		
		begin
			for (g = 0; g < 4; g = g + 1) begin
				ta = 4'b0000; tb = 4'b0000; 
				#(SETTLE);
				ta[g] = 1'b1;
				check_bit(id, g+1, 1'b1, ty[g]);
				#(TPHL-EPS);
				check_bit(id, g+1, 1'b1, ty[g]);
				#(2*EPS);
				check_bit(id, g+1, 1'b0, ty[g]);
			end
		end
	endtask
	task t_PLH;
		input [8*8:1] id;
		integer g;
		
		begin
			for (g = 0; g < 4; g = g + 1) begin
				ta = 4'b1111; tb = 4'b0000; 
				#(SETTLE);
				ta[g] = 1'b0;
				check_bit(id, g+1, 1'b0, ty[g]);
				#(TPLH-EPS);
				check_bit(id, g+1, 1'b0, ty[g]);
				#(2*EPS);
				check_bit(id, g+1, 1'b1, ty[g]);
			end
		end
	endtask
	task t_narrow_pulse;
		input [8*8:1] id;
		integer g;
		begin
			for(g = 0; g < 4; g = g + 1) begin
				ta = 4'b0000; tb = 4'b0000; 
				#(SETTLE);
				ta[g] = 1'b1;
				#(TPHL/2);
				ta[g] = 1'b0;
				#(2*(TPHL+TPLH));
				check_bit(id, g+1, 1'b1, ty[g]);
			end
			for(g = 0; g < 4; g = g + 1) begin
				ta = 4'b1111; tb = 4'b0000; 
				#(SETTLE);
				ta[g] = 1'b0;
				#(TPLH/2);
				ta[g] = 1'b1;
				#(2*(TPLH+TPHL));
				check_bit(id, g+1, 1'b0, ty[g]);
			end
		end

	endtask

	initial begin
		checks = 0; errors = 0;
		#STEP;

		t_truth_table("L02-010");
		t_exhaustive("L02-011");
		t_xz_propagation_and_masking("L02-020");
		t_zero_delay("L02-030");
		t_inv("L02-050");

		t_PLH("L02-040");
		t_PHL("L02-041");
		t_narrow_pulse("L02-042");
		$display("SN74LS02 testbench finished!(time: %tps)", $time);
		if(errors===0)$display("| PASS | checks: %d | errors: 0 | ", checks);
		else $display("| FAIL | checks: %d | errors: %d |", checks, errors);
		$finish;
	end
	initial begin	
		#(TIMEOUT);
		$display("SN74LS02 TIMEOUT!");
		$finish;
	end
endmodule 
`default_nettype wire