module Mux_16_3 (in_a, select, out);
input [4:0]select;
input [31:0]in_a;
output reg [3:0]out;

always @(*)
begin
	case(select)
	5'h06: begin out={in_a[5],in_a[4],in_a[3],in_a[2]}; end
	5'h07: begin out={in_a[6],in_a[5],in_a[4],in_a[3]}; end
	5'h08: begin out={in_a[7],in_a[6],in_a[5],in_a[4]}; end
	5'h09: begin out={in_a[8],in_a[7],in_a[6],in_a[5]}; end
	5'h0a: begin out={in_a[9],in_a[8],in_a[7],in_a[6]}; end
	5'h0b: begin out={in_a[10],in_a[9],in_a[8],in_a[7]}; end
	5'h0c: begin out={in_a[11],in_a[10],in_a[9],in_a[8]}; end
	5'h0d: begin out={in_a[12],in_a[11],in_a[10],in_a[9]}; end
	5'h0e: begin out={in_a[13],in_a[12],in_a[11],in_a[10]}; end
	5'h0f: begin out={in_a[14],in_a[13],in_a[12],in_a[11]}; end
	5'h10: begin out={in_a[15],in_a[14],in_a[13],in_a[12]}; end
        5'h11: begin out={in_a[16],in_a[15],in_a[14],in_a[13]}; end
        5'h12: begin out={in_a[17],in_a[16],in_a[15],in_a[14]}; end
        5'h13: begin out={in_a[18],in_a[17],in_a[16],in_a[15]}; end
        5'h14: begin out={in_a[19],in_a[18],in_a[17],in_a[16]}; end
        5'h15: begin out={in_a[20],in_a[19],in_a[18],in_a[17]}; end
	5'h16: begin out={in_a[21],in_a[20],in_a[19],in_a[18]}; end
	5'h17: begin out={in_a[22],in_a[21],in_a[20],in_a[19]}; end
	5'h18: begin out={in_a[23],in_a[22],in_a[21],in_a[20]}; end
	5'h19: begin out={in_a[24],in_a[23],in_a[22],in_a[21]}; end
	5'h1a: begin out={in_a[25],in_a[24],in_a[23],in_a[22]}; end
	5'h1b: begin out={in_a[26],in_a[25],in_a[24],in_a[23]}; end
	5'h1c: begin out={in_a[27],in_a[26],in_a[25],in_a[24]}; end
	5'h1d: begin out={in_a[28],in_a[27],in_a[26],in_a[25]}; end
	5'h1e: begin out={in_a[29],in_a[28],in_a[27],in_a[26]}; end
	5'h1f: begin out={in_a[30],in_a[29],in_a[28],in_a[27]}; end

	default: begin out=5'b00000; end
	endcase
end

endmodule
