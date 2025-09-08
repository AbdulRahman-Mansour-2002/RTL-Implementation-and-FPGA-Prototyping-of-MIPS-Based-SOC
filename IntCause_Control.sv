module IntCause_Control #(parameter WIDTH = 32 , parameter HAND_NUMBER = 2) (
	input UndefinedInst_flag ,
	input DivBy0_flag ,
	input OverFlow_flag ,
	output reg [HAND_NUMBER - 1 :0] IntCause ,
	output  CauseWrite ,
	output  EPCWrite 
	);

	assign EPCWrite = (  DivBy0_flag || UndefinedInst_flag || OverFlow_flag) ? 1:0 ;

	assign CauseWrite = ( DivBy0_flag || UndefinedInst_flag || OverFlow_flag) ? 1:0 ;

	always @(*) begin
		case ({DivBy0_flag,UndefinedInst_flag,OverFlow_flag}) 
			'b100: IntCause = 'b01;
			'b010: IntCause = 'b10;
			'b001: IntCause = 'b11;
			default : IntCause = 'b00;
		endcase	
	end


	///////////////////////// Assertions /////////////////////////
    `ifdef CAUSE_CTRL
        always_comb begin
			if (DivBy0_flag) 
				intcause_ctrl1: assert final (IntCause == 'b01);
			else if (UndefinedInst_flag)
				intcause_ctrl2: assert final (IntCause == 'b10);
			else if (OverFlow_flag)
				intcause_ctrl3: assert final (IntCause == 'b11);
			else
				intcause_ctrl0: assert final (IntCause == 'b00);
        end
    `endif
endmodule