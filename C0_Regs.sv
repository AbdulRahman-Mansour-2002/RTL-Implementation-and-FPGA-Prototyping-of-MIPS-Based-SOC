module C0_Regs #(parameter WIDTH = 32, parameter HAND_NUMBER = 2, parameter DEPTH = 32) (
	input [WIDTH - 1  :0] PC,
	input [HAND_NUMBER - 1 :0] IntCause ,
	input clk,
	input rstn,
	input CauseWrite,
	input EPCWrite,
	output [WIDTH - 1 :0] Cause,
	output [WIDTH - 1 :0] EPC
	);
	//localparam  Hardware_Interrupt = 32'h00000000;
	//localparam  System_Call        = 32'h00000020;
	localparam  Div_ByZero		   = 32'h00000024;
	localparam  Undefined_Instr	   = 32'h00000028;
	localparam 	Over_Flow		   = 32'h00000030;


	reg [WIDTH - 1 : 0] special_purpose_regs [0:DEPTH - 1] ; //// CAUSE -> 13    EPC -> 14    

	assign Cause = special_purpose_regs [13];
	assign EPC   = special_purpose_regs [14];

	//////////////////////////////////////////////////////////////////////////
	//////////////////// EPC block //////////////////

	always @(posedge clk or negedge rstn) begin 
		if(~rstn) begin
			for (integer i = 0; i < DEPTH; i = i + 1) begin
					special_purpose_regs[i] <= 0;
			end
		end 

		else begin
			if (EPCWrite)
			special_purpose_regs[14] <= PC ;
		end
	end 

	//////////////////////////////////////////////////////////////////////////
	//////////////////// Cause block //////////////////

	always @(posedge clk or negedge rstn) begin 
		if(rstn) begin
			if (CauseWrite) begin
				case (IntCause) 
					'b01 : special_purpose_regs[13] <= Div_ByZero;
					'b10 : special_purpose_regs[13] <= Undefined_Instr; 
					'b11 : special_purpose_regs[13] <= Over_Flow;
				endcase
			end

		end
	end

	///////////////////////// Assertions /////////////////////////
    `ifdef C0_REGS_SIM
			property cause_co1_p;
				@(posedge clk) disable iff ((!rstn)) (CauseWrite && (IntCause == 2'b01)) |=> 
				 (Cause == Div_ByZero);
			endproperty
			cause_co1_a: assert property (cause_co1_p);
			cause_co1_c: cover  property (cause_co1_p);

			property cause_co2_p;
				@(posedge clk) disable iff ((!rstn)) (CauseWrite && (IntCause == 2'b10)) |=> 
				 (Cause == Undefined_Instr);
			endproperty
			cause_co2_a: assert property (cause_co2_p);
			cause_co2_c: cover  property (cause_co2_p);

			property cause_co3_p;
				@(posedge clk) disable iff ((!rstn)) (CauseWrite && (IntCause == 2'b11)) |=> 
				 (Cause == Over_Flow);
			endproperty
			cause_co3_a: assert property (cause_co3_p);
			cause_co3_c: cover  property (cause_co3_p);

			property epc_co_p;
				@(posedge clk) disable iff ((!rstn)) (EPCWrite) |=> (EPC == $past(PC));
			endproperty
			epc_co_a: assert property (epc_co_p);
			epc_co_c: cover  property (epc_co_p);
    `endif
endmodule 