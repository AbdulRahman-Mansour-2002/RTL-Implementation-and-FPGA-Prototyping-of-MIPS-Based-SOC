module Extend_unite  (
	input [15 : 0 ]  imm,
	input [1:0] ext_logic,
	output reg [31 : 0] out
);
	always @(*) begin 
		case (ext_logic) 
			2'b00:
				out = {{16{imm [15]}}, imm};
			2'b01:
				out = {16'b0, imm};
			2'b10:
				out = {imm, 16'b0};
			2'b11 : out = {26'b0, imm[10:6]};
			default:
				out = {{16{imm [15]}}, imm};
		endcase
	end



	///////////////////////// Assertions /////////////////////////
	`ifdef SIGN_EXT_SIM
        always_comb begin 
			if (ext_logic == 2'b01)
				sign_ext1_a: assert final (out == {16'b0, imm});
			else if (ext_logic == 2'b10)
				sign_ext2_a: assert final (out == {imm, 16'b0});
			else
				sign_ext0_a: assert final (out == {{16{imm [15]}}, imm});
        end
    `endif
endmodule