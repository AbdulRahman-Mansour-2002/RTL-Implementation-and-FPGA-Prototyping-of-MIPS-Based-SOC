module P_Encoder (in_a, out_a);
input [31:0]in_a;
output reg [4:0]out_a;

always @(*)
begin
	case(in_a)
	32'h00000001: out_a=5'h00;
	32'h00000002: out_a=5'h01;
	32'h00000004: out_a=5'h02;
	32'h00000008: out_a=5'h03;
	32'h00000010: out_a=5'h04;
	32'h00000020: out_a=5'h05;
	32'h00000040: out_a=5'h06;
	32'h00000080: out_a=5'h07;
	32'h00000100: out_a=5'h08;
	32'h00000200: out_a=5'h09;
	32'h00000400: out_a=5'h0a;
	32'h00000800: out_a=5'h0b;
	32'h00001000: out_a=5'h0c;
	32'h00002000: out_a=5'h0d;
	32'h00004000: out_a=5'h0e;
	32'h00008000: out_a=5'h0f;
    32'h00010000: out_a=5'h10;
	32'h00020000: out_a=5'h11;
	32'h00040000: out_a=5'h12;
	32'h00080000: out_a=5'h13;
	32'h00100000: out_a=5'h14;
	32'h00200000: out_a=5'h15;
	32'h00400000: out_a=5'h16;
	32'h00800000: out_a=5'h17;
	32'h01000000: out_a=5'h18;
	32'h02000000: out_a=5'h19;
	32'h04000000: out_a=5'h1a;
	32'h08000000: out_a=5'h1b;
	32'h10000000: out_a=5'h1c;
	32'h20000000: out_a=5'h1d;
	32'h40000000: out_a=5'h1e;
	32'h80000000: out_a=5'h1f;

	default: out_a=5'h0;
	endcase
end

endmodule