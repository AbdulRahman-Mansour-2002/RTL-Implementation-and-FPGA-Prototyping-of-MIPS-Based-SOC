module Coprocessor0_TOP #(parameter WIDTH = 32 , parameter HAND_NUMBER = 2) (
	input [WIDTH - 1  :0] PC ,
	input [$clog2(WIDTH) - 1 :0] rs ,
	input [$clog2(WIDTH) - 1 :0] rd ,
	input UndefinedInst_flag ,
	input DivBy0_flag ,
	input OverFlow_flag , 
	input clk ,
	input rstn ,
	output [WIDTH - 1 :0] C0
);
	wire [WIDTH - 1 :0] Cause , EPC ;
	wire [HAND_NUMBER - 1 :0] IntCause ;
	wire EPCWrite , CauseWrite ;


	C0_Regs Regs (.PC(PC) ,
				.IntCause(IntCause) ,
				.clk(clk) ,
				.rstn(rstn) ,
				.CauseWrite(CauseWrite) ,
				.EPCWrite(EPCWrite) ,
				.Cause(Cause) ,
				.EPC(EPC)
				) ;


	IntCause_Control control (.UndefinedInst_flag(UndefinedInst_flag) ,
							.DivBy0_flag(DivBy0_flag) ,
							.OverFlow_flag(OverFlow_flag) ,
							.IntCause(IntCause),
							.EPCWrite(EPCWrite),
							.CauseWrite(CauseWrite)

							) ;


	mfc0 mfc0_dut (.Cause(Cause) ,
				.EPC(EPC) ,
				.rs(rs) ,
				.rd(rd) ,
				.C0(C0)
				) ;

endmodule