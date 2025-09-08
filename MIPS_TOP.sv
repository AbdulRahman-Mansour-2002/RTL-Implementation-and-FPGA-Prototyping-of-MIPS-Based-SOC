import enums_pkg::*;

module MIPS (
    input  logic clk, rst, WE, 
    input  logic [31:0] W_Data, HRDATA ,
    output logic [31:0] EPC , test , HWDATA , HADDR  , 
    output logic HWRITE 
);
    logic [31:0] PC, PC0 , PCplus4 , PCBranch, JALR , test_value; 
    logic [27:0] JAL;
    logic  JJR , Write_prediction , incorrect;
    logic Branch_ut_out , divide_by_zero; 
    logic [4:0] RsE, RtE, WriteRegM, WriteRegW;
    logic RegWriteW, RegWriteM;
    logic MULT_en, MULT_done, OverFlow;
    logic [2:0] MemToRegE, MemToRegM;
    logic RegWriteE;
    logic [4:0] RsD, RtD;
    logic BranchD , UNKNOWN;
    logic [4:0] WriteRegE;
    logic  ForwardBD, ForwardAD ;
    logic [1:0] ForwardAE, ForwardBE ;
    logic StallF, StallD, StallE,FlushE, FlushM;
    logic [31:0] instr;
    logic Prediction , Valid ;
    logic [31:0] ForwardM, Data, PCD;

    IF_stage IF(.clk(clk), .En(StallF), .rst(rst), .Branch_ut_out(Branch_ut_out) , .PC(PC), .OverFlow(OverFlow),
     .PCBranch(PCBranch), .JALR(JALR), .JJR(JJR),.PC_Pls4(PCplus4), .instr(instr), .WE(WE), .W_Data(W_Data) , .UNKNOWN(UNKNOWN),
     .Prediction(Prediction) , .Valid(Valid) , .Write_prediction(Write_prediction) , .incorrect(incorrect) ,.PC_DE(PCD)
     );

    HAZARD_UNITE HAZARD_ut (.RsE(RsE), .RtE(RtE),.WriteRegM(WriteRegM), .WriteRegW(WriteRegW), .RegWriteW(RegWriteW), .RegWriteM(RegWriteM),
     .MUL_EN(MULT_en), .MUL_DONE(MULT_done), .MemToRegE(MemToRegE), .RegWriteE(RegWriteE), .RsD(RsD), .RtD(RtD), .OverFlow(OverFlow) ,
     .MemToRegM(MemToRegM), .BranchD(BranchD), .WriteRegE(WriteRegE), .ForwardAD(ForwardAD), .ForwardBD(ForwardBD), .Jump(JJR), .divide_by_zero(divide_by_zero),
     .ForwardAE(ForwardAE), .ForwardBE(ForwardBE), .StallF(StallF), .StallD(StallD), .StallE(StallE), .FlushE(FlushE), .FlushM(FlushM),
     .BRANCH_PredectD(Prediction) , .UNKNOWN(UNKNOWN)
     );
    
    logic MemWriteD, RegWriteD,  AluSrcAD, AluSrcBD;
    logic [1:0]  RegDestD;
    alu_e ALU_control;
    logic [2:0] S_type, MemToRegD,EX_outD;
    logic [3:0] MUL_control ;
    logic [31:0] Data1, Data2 ,  PC_PlsD, SignExxD;
    logic [4:0] RdD;

    ID_stage ID (
        .clk(clk), .rst(rst), .En(StallD),
        .instr(instr), .PC_Pls4(PCplus4), .ALUoutM(ForwardM), .PC(PC),
        .WriteBack(Data), .RegWriteW(RegWriteW), .ForwardAD(ForwardAD),
        .ForwardBD(ForwardBD), .MemWrite(MemWriteD), .RegWrite(RegWriteD),
        .AluSrcA(AluSrcAD), .AluSrcB(AluSrcBD), .Branch_ut_out(Branch_ut_out),
        .RegDest(RegDestD), .MemToReg(MemToRegD), .EX_out(EX_outD), .test(test),
        .ALU_control(ALU_control), .S_type(S_type), .MUL_control(MUL_control),
        .Data1(Data1), .Data2(Data2), .PC_Pls(PC_PlsD), .SignExx(SignExxD), .divide_by_zero(divide_by_zero),
         .RsD(RsD), .RtD(RtD), .RdD(RdD),.JJR(JJR), .JR(JALR), .OverFlow(OverFlow),
        .PCBranch(PCBranch), .WriteRegW(WriteRegW), .Branch(BranchD), .PCD(PCD) , .UNKNOWN(UNKNOWN),
        .Prediction(Prediction) , .Valid(Valid), .Write_prediction(Write_prediction) , .incorrect(incorrect)
    );


    logic  MemWriteE;
    logic [2:0] EX_outE ;
    logic [2:0] S_typeE;
    logic [31:0] MULoutE , AluoutE , SignExxE,WriteDataE, PC_PlsE, C0E, PCE,C0 , LOE , HIE , WriteDataM; 
    EX_STAGE EX (
            .clk(clk), .rst(rst), .En(StallE), .CLR(FlushE),
            .Data1(Data1), .Data2(Data2), .PC_PlsD(PC_PlsD),
            .SignExxD(SignExxD), .RsD(RsD), .RtD(RtD), .RdD(RdD),
            .RegDestD(RegDestD), .MemToRegD(MemToRegD), .EX_outD(EX_outD),
            .ALU_control(ALU_control), .S_type(S_type), .MUL_control(MUL_control),
            .MemWriteD(MemWriteD), .RegWriteD(RegWriteD), .AluSrcAD(AluSrcAD),
            .AluSrcBD(AluSrcBD), .ForwardAE(ForwardAE), .ForwardBE(ForwardBE),
            .MemToRegE(MemToRegE), .MemWriteE(MemWriteE), .RegWriteE(RegWriteE),
            .S_typeE(S_typeE), .MULoutE(MULoutE),.AluoutE(AluoutE),.SignExxE(SignExxE) , .WriteDataE(WriteDataE),
            .PC_plsE(PC_PlsE), .WriteRegE(WriteRegE), .MULT_en(MULT_en),
            .MULT_done(MULT_done), .RsE(RsE), .RtE(RtE), .EX_outE(EX_outE),
            .FrWR(Data), .FrMEM(ForwardM)  , .C0(C0),.C0E(C0E) , .PCD(PCD) , .PCE(PCE) , .OverFlow(OverFlow),
            .LOE(LOE) , .HIE(HIE) , .divide_by_zero(divide_by_zero) 
    );
  
    logic [31:0] ReadDataM, PC_PlsM, C0M , LOM , HIM;
    logic [31:0] MULoutM,AluoutM , SignExxM;
    IMSTAGE IM (
        .clk(clk), .rst(rst), .CLR(FlushM),.MULoutE(MULoutE),.AluoutE(AluoutE),.SignExxE(SignExxE),
         .WriteDataE(WriteDataE), .PC_PlsE(PC_PlsE),
        .WriteRegE(WriteRegE), .MemToRegE(MemToRegE),
        .MemWriteE(MemWriteE), .RegWriteE(RegWriteE), .HWRITE(HWRITE) ,
        .S_typeE(S_typeE), .ForwardM(ForwardM), .RD(ReadDataM),
        .PC_PlsM(PC_PlsM), .test_value(test_value), .WriteDataM(WriteDataM) ,
        .WriteRegM(WriteRegM), .MemToRegM(MemToRegM), 
        .RegWriteM(RegWriteM), .EX_outE(EX_outE) , .LOE(LOE) , .HIE(HIE), .LOM(LOM) , .HIM(HIM),
        .MULoutM(MULoutM),.AluoutM(AluoutM),.SignExxM(SignExxM), .C0E(C0E) , .C0M(C0M)
    );

    assign HADDR = AluoutE ;

    WRSTAGE WRstage (
    .clk(clk), .rst(rst), .C0M(C0M), .LOM(LOM) , .HIM(HIM), .WriteDataM(WriteDataM), .HWDATA(HWDATA),
    .ReadDataM(HRDATA), .MULoutM(MULoutM),.AluoutM(AluoutM),.SignExxM(SignExxM), .PC_PlsM(PC_PlsM),
    .WriteRegM(WriteRegM), .MemToRegM(MemToRegM), .RegWriteM(RegWriteM),
    .RegWriteW(RegWriteW), .Data(Data), .WriteRegW(WriteRegW)
    );
    
    always_comb begin
        if(OverFlow || divide_by_zero) 
           EPC = PC_PlsE ;
       else if (JJR == 2'b11) 
           EPC = PC_PlsD ;
       else
           EPC = 0 ;   
        end
    Coprocessor0_TOP CO0 (
            .PC(EPC) ,
            .rs(RsD) ,
            .rd(RdD) ,
            .UndefinedInst_flag((JJR == 2'b11)) ,
            .DivBy0_flag(divide_by_zero),
            .OverFlow_flag(OverFlow),
            .clk(clk),
            .rstn(rst),
            .C0(C0)
            );
   
endmodule