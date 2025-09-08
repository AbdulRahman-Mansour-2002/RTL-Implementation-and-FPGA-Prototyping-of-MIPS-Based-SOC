import enums_pkg::*;

module EX_STAGE (
    input logic clk, rst, CLR, En,
    input logic [31:0] Data1, Data2, PC_PlsD, SignExxD,PCD,
    input logic [4:0] RsD, RtD, RdD, 
    input logic [1:0]  RegDestD ,
    input logic [2:0] EX_outD ,
    input alu_e ALU_control, 
    input logic [2:0] S_type, MemToRegD,
    input logic [3:0] MUL_control,
    input logic MemWriteD, RegWriteD, AluSrcAD, AluSrcBD,
    input logic [1:0] ForwardAE, ForwardBE,
    input logic [31:0] FrWR, FrMEM,C0,
    

    output logic [2:0]  MemToRegE,
    output logic [2:0] EX_outE ,
    output logic  MemWriteE, RegWriteE, OverFlow,
    output logic [2:0] S_typeE,
    output logic [31:0]  WriteDataE, PC_plsE, MULoutE , AluoutE , SignExxE,C0E, PCE, LOE , HIE,
    output logic [4:0] WriteRegE,
    output logic MULT_en, MULT_done, divide_by_zero ,
    output logic [4:0] RsE, RtE
); 
    logic [31:0] Data1E, Data2E, PC_PlsE;
    logic [4:0]  RdE;
    logic [1:0]  RegDestE  ;
    logic [3:0] ALU_controlE;
    logic [3:0] MUL_controlE;
    logic  AluSrcAE, AluSrcBE;

    always_ff @(posedge clk or negedge rst) begin
        if (!rst) begin
            MemToRegE <= 0;
            MemWriteE <= 0;
            S_typeE   <= 0;
            PC_plsE <= 0;
            RsE <= 0;
            RtE <= 0;
            Data1E <= 0;
            Data2E <= 0;
            SignExxE <= 0;
            RdE <= 0;
            RegDestE <= 0;
            EX_outE <= 0;
            ALU_controlE <= 0;
            MUL_controlE <= 0;
            AluSrcAE <= 0;
            AluSrcBE <= 0;
            RegWriteE <= 0;
            C0E <= 0 ;
            PCE <= 0;
            end
        else if (En) begin
            MemToRegE <= MemToRegE;
            MemWriteE <= MemWriteE; 
            S_typeE   <= S_typeE;
            PC_plsE <= PC_plsE;
            RsE <= RsE;
            RtE <= RtE;
            Data1E <= Data1E;
            Data2E <= Data2E;
            SignExxE <= SignExxE;
            RdE <= RdE;
            RegDestE <= RegDestE;
            EX_outE <= EX_outE;
            ALU_controlE <= ALU_controlE;
            MUL_controlE <= MUL_controlE;
            AluSrcAE <= AluSrcAE;
            AluSrcBE <= AluSrcBE;
            RegWriteE <= RegWriteE;
            C0E <= C0E ;
            PCE<= PCE;
        end

        else if (CLR) begin
            MemToRegE <= 0;
            MemWriteE <= 0; 
            S_typeE   <= 0;
            PC_plsE <= 0;
            RsE <= 0;
            RtE <= 0;
            Data1E <= 0;
            Data2E <= 0;
            PC_PlsE <= 0;
            SignExxE <= 0;
            RdE <= 0;
            RegDestE <= 0;
            EX_outE <= 0;
            ALU_controlE <= 0;
            MUL_controlE <= 0;
            AluSrcAE <= 0;
            AluSrcBE <= 0;
            RegWriteE <= 0;
            C0E<= 0 ;
            PCE <= 0 ;
        end

        else begin
            MemToRegE <= MemToRegD;
            MemWriteE <= MemWriteD; 
            S_typeE   <= S_type;
            PC_plsE <= PC_PlsD;
            RsE <= RsD;
            RtE <= RtD;
            Data1E <= Data1;
            Data2E <= Data2;
            SignExxE <= SignExxD;
            RdE <= RdD;
            RegDestE <= RegDestD;
            EX_outE <= EX_outD;
            ALU_controlE <= ALU_control;
            MUL_controlE <= MUL_control;
            AluSrcAE <= AluSrcAD;
            AluSrcBE <= AluSrcBD;
            RegWriteE <= RegWriteD;
            C0E <= C0 ;
            PCE <= PCD ;
        end
    end

    always_comb begin
        case (RegDestE)
            2'b00: WriteRegE = RtE;
            2'b01: WriteRegE = RdE;
            2'b10: WriteRegE = 5'd31;
            default: begin
                WriteRegE = RtE;
            end
        endcase
    end


    logic [31:0] SrcA_0, SrcB_0, SrcA, SrcB;

    always_comb begin
        case (ForwardAE)
            2'b00: SrcA_0 = Data1E;
            2'b01: SrcA_0 = FrWR;
            2'b10: SrcA_0 = FrMEM;
            default: begin
                SrcA_0 = Data1E;
            end
        endcase
    end
    always_comb begin
        case (ForwardBE)
            2'b00: SrcB_0 = Data2E;
            2'b01: SrcB_0 = FrWR;
            2'b10: SrcB_0 = FrMEM;
            default: begin
                SrcB_0 = Data2E;
            end
        endcase
    end

    assign SrcA = AluSrcAE ? SignExxE: SrcA_0;
    assign SrcB = AluSrcBE ? SignExxE: SrcB_0;

    ALU Alu_ut (.ALU_Control(alu_e'(ALU_controlE)), .A(SrcA), .B(SrcB)
    , .ALU_out(AluoutE) , .overflow(OverFlow)) ;


    MUL_top MUL_ut (
    .clk(clk), .rst(rst),
    .MUL_FUNC(MUL_controlE),
    .A(SrcA), .B(SrcB), .divide_by_zero(divide_by_zero),
    .MUL_OUT(MULoutE), .en(MULT_en), .done(MULT_done), .HI(HIE) , .LO(LOE)
    );

    assign WriteDataE = SrcB_0;
   


	///////////////////////// Assertions /////////////////////////
    `ifdef EX_STAGE_SIM
        always_comb begin
            case (RegDestE)
                2'b01:     WriteRegE_a1: assert final (WriteRegE === RdE);
                2'b10:     WriteRegE_a2: assert final (WriteRegE === 5'd31);
                default:   WriteRegE_a0: assert final (WriteRegE ===  RtE);
            endcase
        end

        always_comb begin
            case (ForwardAE)
                2'b01:     forwardA_a1: assert final (SrcA_0 === FrWR);
                2'b10:     forwardA_a2: assert final (SrcA_0 === FrMEM);
                default:   forwardA_a0: assert final (SrcA_0 === Data1E);
            endcase
        end

        always_comb begin
            case (ForwardBE)
                2'b01:     forwardB_a1: assert final (SrcB_0 === FrWR);
                2'b10:     forwardB_a2: assert final (SrcB_0 === FrMEM);
                default:   forwardB_a0: assert final (SrcB_0 === Data2E);
            endcase
        end

        always_comb begin
            case (AluSrcAE)
                1'b0:      alusrcA_a0: assert final (SrcA === SrcA_0);
                default:   alusrcA_a1: assert final (SrcA === SignExxE);
            endcase
        end

        always_comb begin
            case (AluSrcBE)
                1'b0:      alusrcB_a0: assert final (SrcB === SrcB_0);
                default:   alusrcB_a1: assert final (SrcB === SignExxE);
            endcase
        end   
    `endif
endmodule