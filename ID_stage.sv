import enums_pkg::*;

module ID_stage (
    input  logic clk , rst , En , 
    input  logic[31:0] instr , PC_Pls4 , ALUoutM ,WriteBack , PC,
    input  logic RegWriteW  , OverFlow ,divide_by_zero,
    input  logic ForwardBD ,ForwardAD,Prediction , Valid,
    input  logic [4:0] WriteRegW ,
    output logic MemWrite, RegWrite , AluSrcA , AluSrcB , Branch_ut_out ,Branch ,JJR, Write_prediction , incorrect, UNKNOWN,
    output logic [1:0]  RegDest  ,
    output alu_e ALU_control ,
    output logic [2:0] S_type  ,MemToReg, EX_out ,
    output logic [3:0] MUL_control,
    output logic [31:0] Data1 , Data2 , PC_Pls , JR , PCBranch , SignExx ,PCD,test,
    output logic [4:0] RsD , RtD , RdD 
);
    logic [31:0] instr_reg , PC_Pls4_reg;
    logic CLR ;

    logic Prediction_reg , Valid_reg ;

   
    
    always_ff @(posedge clk or negedge rst) begin
        if(!rst) begin 
            PC_Pls4_reg <= 0 ;
            PCD <= 0;
            instr_reg   <= 32'b0 ;
            Prediction_reg <= 0 ;
            Valid_reg <= 0 ;
        end
        else if (En) begin
            instr_reg <= instr_reg ;
            PC_Pls4_reg <= PC_Pls4_reg ;
            PCD <= PCD ;
            Prediction_reg <= Prediction_reg ;
            Valid_reg <= Valid_reg ;
        end
        else if (CLR) begin
            instr_reg   <= 0 ;
            PC_Pls4_reg <= 0 ;
            PCD <= 0;
            Prediction_reg <= 0 ;
            Valid_reg <= 0 ;
        end
        else begin
            instr_reg <=  instr ;
            PC_Pls4_reg <= PC_Pls4 ;
            PCD <= PC ;
            Prediction_reg <=Prediction ;
            Valid_reg <=  Valid;
        end
    end

    assign RsD = instr_reg[25:21] ;
    assign RtD = instr_reg[20:16] ;
    assign RdD = instr_reg[15:11] ;

  

    logic [31:0] RD1 , RD2 ;
    register_file reg_file (.clk(clk) , .rst(rst) , .WE(RegWriteW) 
     , .RA1(instr_reg[25:21]) , .RA2(instr_reg[20:16]) , .WA(WriteRegW)
         , .WD(WriteBack), .RD1(RD1) , .RD2(RD2) , .test(test)) ;

    always_comb begin
        case(ForwardAD) 
        1'b0 : Data1 = RD1 ;
        1'b1 : Data1 = ALUoutM ;
        default : Data1 = RD1 ;
        endcase
    end
    always_comb begin
        case(ForwardBD) 
        1'b0 : Data2 = RD2 ;
        1'b1 : Data2 = ALUoutM ;
        default : Data2 = RD2 ;
        endcase
    end

    always_comb begin

        if((Valid_reg == 0) && (Branch) && (En == 0)) begin
            Write_prediction = 1 ;
        end
        else if ((Valid_reg == 1) && (incorrect) && (En == 0))begin
            Write_prediction = 1 ;
        end
        else 
            Write_prediction = 0 ;
    end
    assign incorrect = (Branch_ut_out == Prediction_reg ) ? 0 : 1 ;

    assign  JR = Data1 ; 


    logic [1:0] Extend_logic  ;
    CONTROL_UNIT CONTROL (
        .opcode(opcode_e'(instr_reg[31:26])) , .func(functR_e'(instr_reg[5:0])) ,
        .Branch(Branch) , .MemWrite(MemWrite) , .RegWrite(RegWrite),
        .AluSrcA(AluSrcA) , .AluSrcB(AluSrcB) , .RegDest(RegDest) ,
        .MemToReg(MemToReg) , .EX_out(EX_out) , .Extend_logic(Extend_logic), .UNKNOWN(UNKNOWN) ,
        .JJR(JJR) , .ALU_control(ALU_control) , .S_type(S_type) , .MUL_control(MUL_control)
    );

    assign CLR = incorrect || (JJR) || OverFlow || divide_by_zero;


    Extend_unite EX_UT (.imm(instr_reg[15:0]) , .ext_logic(Extend_logic) ,
            .out(SignExx) ) ;

    always_comb begin
        if((Branch_ut_out == 0) && (Prediction_reg == 1))
             PCBranch  = PC_Pls4_reg ;
        else if ((Branch_ut_out == 0) && (Prediction_reg == 0)) begin
            PCBranch  = PC_Pls4_reg ;
        end
        else
            PCBranch = (SignExx << 2) + PC_Pls4_reg ;
    end
    

    Branch_Unit BB_UT ( .RD1(Data1) , .RD2(Data2) , .opcode(opcode_e'(instr_reg[31:26])) ,
     .rt(instr_reg[20:16]) , .Branch(Branch) , .Branch_signal(Branch_ut_out));

    assign PC_Pls = PC_Pls4_reg ;
endmodule