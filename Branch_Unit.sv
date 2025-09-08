import enums_pkg::*;

module Branch_Unit (
	input Branch,
	input [4:0] rt, 
	input opcode_e opcode,
	input [31:0] RD1, RD2,
	output reg Branch_signal
);
	always @(*) begin 
		if(!Branch) 
			Branch_signal  = 0;
		else 
			case (opcode)
                BLTZ: 		Branch_signal = (((rt == 0) && (RD1 < 0)) || ((rt == 1) && (RD1 >= 0)));
                BEQ: 		Branch_signal = (RD1 == RD2);
                BNE:		Branch_signal = (RD1 != RD2);
                BLEZ: 		Branch_signal = (RD1 <= 0);
                BGTZ: 		Branch_signal = (RD1 > 0);
                default : 	Branch_signal = 0;
			endcase
	end


	///////////////////////// Assertions /////////////////////////
    `ifdef BRANCH_SIM
        always_comb begin 
            if (Branch)
                case (opcode)
                    BLTZ: 	    br_BLTZ:    assert final (Branch_signal == (((rt == 0) && (RD1 < 0)) || ((rt == 1) && (RD1 > 0))));
                    BEQ: 	    br_BEQ:     assert final (Branch_signal == (RD1 == RD2));
                    BNE:	    br_BNE:     assert final (Branch_signal == (RD1 != RD2));
                    BLEZ: 	    br_BLEZ:    assert final (Branch_signal == (RD1 <= 0));
                    BGTZ: 	    br_BGTZ:    assert final (Branch_signal == (RD1 > 0));
                    default :   br_default: assert final (Branch_signal == 0);
			endcase
            else
                br_not_branch: assert final (Branch_signal == 0);
        end
    `endif
endmodule