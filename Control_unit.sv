import enums_pkg::*;

module CONTROL_UNIT (
    input  opcode_e opcode,
    input  functR_e func,
    output logic Branch, MemWrite, RegWrite, AluSrcA, AluSrcB,JJR,UNKNOWN,
    output logic [1:0] RegDest, Extend_logic,
    output logic [2:0] MemToReg ,EX_out,
    output alu_e ALU_control,
    output logic [2:0] S_type,
    output logic [3:0] MUL_control
);
    always_comb begin
        UNKNOWN = 0;
        case (opcode)
            R_TYPE : begin
                case (func)
                    SLL : begin 
                        Branch = 0;   JJR = 0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 1;    AluSrcB = 0;
                        ALU_control = SHIFT_LIFT_a;  EX_out = 3'b01;  Extend_logic = 2'b11;
                        MUL_control = 0;
                    end
                    SRL : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 1;    AluSrcB = 0;
                        ALU_control = SHIFT_RIGHT_a;  EX_out = 3'b01;  Extend_logic = 2'b11;
                        MUL_control = 0;
                    end
                    SRA : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 1;    AluSrcB = 0;
                        ALU_control = SHIFT_ARH_a;  EX_out = 3'b01;  Extend_logic = 2'b11;
                        MUL_control = 0;
                    end
                    SLLV : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = SHIFT_LIFT_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;

                    end
                    SRLV : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = SHIFT_RIGHT_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    SRAV : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = SHIFT_ARH_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    JR : begin 
                        Branch = 0;   JJR =1; RegDest = 0;
                        MemToReg = 0; MemWrite =0;    RegWrite =0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 0;
                    end
                    JALR : begin 
                        Branch = 0;   JJR =1; RegDest = 2'b10;
                        MemToReg = 3'b100; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 0;
                    end
                    MFHI : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b01;
                        MemToReg = 3'b110; MemWrite =0;    RegWrite = 1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b100;  Extend_logic = 0;
                        MUL_control = 4;
                    end
                    MTHI : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b010; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 5;
                    end
                    MFLO : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b01;
                        MemToReg = 3'b111 ; MemWrite =0;    RegWrite = 1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b101;  Extend_logic = 0;
                        MUL_control = 7;
                    end
                    MTLO : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b010; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 6;
                    end
                    MULT : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b010; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 1;
                    end
                  /*  
                    DIV : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b000; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 8 ;
                    end
                    
                     DIVU : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b000; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 9 ;
                    end
                    */
                    
                    MULTU : begin 
                        Branch = 0;   JJR =0; RegDest = 2'b00;
                        MemToReg = 3'b010; MemWrite =0;    RegWrite = 0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 3;
                    end
                    ADD : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    ADDU : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = ADD_UN_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    SUB : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = SUB_SIGN_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    SUBU : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = SUB_UN_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    AND : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = AND_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    OR : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = OR_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    XOR : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = XOR_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    NOR :  begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOR_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    SLT : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = less_sign_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    SLTU : begin 
                        Branch = 0;   JJR =0; RegDest =1;
                        MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = less_un_a;  EX_out = 3'b01;  Extend_logic = 1;
                        MUL_control = 0;
                    end
                    default: begin
                        Branch = 0;   JJR =2'b11; RegDest =0;
                        MemToReg = 0; MemWrite =0;    RegWrite =0;
                        S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                        ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                        MUL_control = 0;
                    end
                endcase
            end
            BLTZ, BEQ, BNE, BLEZ, BGTZ : begin 
                    Branch = 1;   JJR =0; RegDest =0;
                    MemToReg = 0; MemWrite =0;    RegWrite =0;
                    S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                    ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                    MUL_control = 0;
            end
            
            MFC0 : begin 
                Branch = 0;   JJR = 2'b00; RegDest =0;
                MemToReg = 3'b101; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b11;  Extend_logic = 0;
                MUL_control = 0;
            end
            
            J : begin 
                Branch = 0;   JJR = 0; RegDest =0;
                MemToReg = 0; MemWrite =0;    RegWrite =0;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                MUL_control = 0;
            end
            JAL : begin 
                Branch = 0;   JJR = 0; RegDest =2'b10;
                MemToReg = 3'b100; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b00;  Extend_logic = 0;
                MUL_control = 0;
            end
            ADDI : begin 
                Branch = 0;   JJR = 0; RegDest =2'b00;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = ADD_sign_a;  EX_out = 3'b001;  Extend_logic = 2'b00;
                MUL_control = 0;
            end
            ADDIU : begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = ADD_UN_a;  EX_out = 3'b001;  Extend_logic = 2'b00;
                MUL_control = 0;
            end
            SLTI : begin 
                Branch = 0;   JJR = 2'b00; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = less_sign_a;  EX_out = 3'b001;  Extend_logic = 0;
                MUL_control = 0;
            end

            SLTIU : begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = less_un_a;  EX_out = 3'b001;  Extend_logic = 0;
                MUL_control = 0;
            end
            ANDI : begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = AND_a;  EX_out = 3'b001;  Extend_logic = 2'b01;
                MUL_control = 0;
            end
            ORI :  begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = OR_a;  EX_out = 3'b001;  Extend_logic = 2'b01;
                MUL_control = 0;
            end
            XORI :  begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b001; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 1;
                ALU_control = XOR_a;  EX_out = 3'b001;  Extend_logic = 2'b01;
                MUL_control = 0;
            end
            LUI : begin 
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b011; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b010;  Extend_logic = 2'b10;
                MUL_control = 0;
            end

            MUL : begin if(func == 2) begin
                Branch = 0;   JJR = 0; RegDest =2'b01;
                MemToReg = 3'b010; MemWrite =0;    RegWrite =1;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b0;  Extend_logic = 2'b0;
                MUL_control = 2;
            end
            else begin
                Branch = 0;   JJR = 0; RegDest =2'b0;
                MemToReg = 3'b0; MemWrite =0;    RegWrite =0;
                S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                ALU_control = NOP_a;  EX_out = 3'b0;  Extend_logic = 2'b0;
                MUL_control = 0;
            end
        end
        LB : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =0;    RegWrite =1;
            S_type  = 1;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        LH : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =0;    RegWrite =1;
            S_type  = 2;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        LW : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =0;    RegWrite =1;
            S_type  = 3'b011;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        LBU :  begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =0;    RegWrite =1;
            S_type  = 3;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        LHU :  begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =0;    RegWrite =1;
            S_type  = 4;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        SB : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =1;    RegWrite =0;
            S_type  = 1;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        SH : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =1;    RegWrite =0;
            S_type  = 2;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
        SW : begin
            Branch = 0;   JJR = 0; RegDest =2'b0;
            MemToReg = 3'b0; MemWrite =1;    RegWrite =0;
            S_type  = 3'b011;  AluSrcA = 0;    AluSrcB = 1;
            ALU_control = ADD_sign_a;  EX_out = 3'b01;  Extend_logic = 2'b0;
            MUL_control = 0;
        end
            default: 
                begin
                    Branch = 0;   JJR =0; RegDest =2'b0;
                    MemToReg = 3'b0; MemWrite =0;    RegWrite =0;
                    S_type  = 0;  AluSrcA = 0;    AluSrcB = 0;
                    ALU_control = NOP_a;  EX_out = 3'b0;  Extend_logic = 2'b0;
                    MUL_control = 0; UNKNOWN = 1;
                end
        endcase
    end
    


     ///////////////////////// Assertions /////////////////////////
    `ifdef CU_SIM 
    always_comb begin
        cu_branch: assert final (Branch === (opcode inside {BLTZ, [BEQ:BGTZ]}));
    end

    always_comb begin
        cu_MemWrite: assert final (MemWrite === (opcode inside {[SB:SW]}));
    end

    always_comb begin 
        cu_RegWrite: assert final (RegWrite === ((opcode inside {JAL, [ADDI:MFC0], [LB:LHU]}) || ((opcode == MUL) && (func == 2)) || ((opcode == R_TYPE) && (!(func inside {JR, MTHI, [MTLO:DIVU]})))));
    end

    always_comb begin
        cu_AluSrcA: assert final (AluSrcA === ((opcode == R_TYPE) && (func inside {[SLL:SRA]})));
    end

    always_comb begin
        cu_AluSrcB: assert final (AluSrcB === (opcode inside {[ADDI:XORI], [LB:SW]}));
    end

    always_comb begin
        if ((opcode == R_TYPE) && (func inside {[JR:JALR]}))
            cu_JJR2: assert final (JJR == 2'b10);
        else if (opcode inside {[J:JAL]})
            cu_JJR1: assert final (JJR == 2'b01);
        else 
            cu_JJR0: assert final (JJR == 2'b00);
    end

    always_comb begin
        if (((opcode == R_TYPE) && (!(func inside {[JR:JALR], MTHI, [MTLO:DIVU]}))) || ((opcode == MUL) && (func == 2)))
            cu_RegDest1: assert final (RegDest == 2'b01);
        else if ((opcode == JAL) || ((opcode == R_TYPE) && (func == JALR)))
            cu_RegDest2: assert final (RegDest == 2'b10); 
        else 
            cu_RegDest0: assert final (RegDest == 2'b00);
    end

    always_comb begin
        if (((opcode == R_TYPE) && (!(func inside {[JR:JALR], [MFHI:DIVU]}))) || (opcode inside {[ADDI:XORI]}))
            cu_MemToReg1: assert final (MemToReg == 3'b001);
        else if (((opcode == MUL) && (func == 2)) || ((opcode == R_TYPE) && (func inside {MTHI, [MTLO:DIVU]})))
            cu_MemToReg2: assert final (MemToReg == 3'b010);
        else if (opcode == LUI)
            cu_MemToReg3: assert final (MemToReg == 3'b011);
        else if ((opcode == JAL) || ((opcode == R_TYPE) && (func == JALR)))
            cu_MemToReg4: assert final (MemToReg == 3'b100); 
        else if (opcode == MFC0)
            cu_MemToReg5: assert final (MemToReg == 3'b101); 
        else if ((opcode == R_TYPE) && (func == MFHI))
            cu_MemToReg6: assert final (MemToReg == 3'b110); 
        else if ((opcode == R_TYPE) && (func == MFLO))
            cu_MemToReg7: assert final (MemToReg == 3'b111); 
        else 
            cu_MemToReg0: assert final (MemToReg == 3'b000);
    end


    always_comb begin
        if (((opcode == R_TYPE) && (!(func inside {[JR:DIVU]}))) || (opcode inside {[ADDI:XORI], [LB:SW]}))
            cu_EX_out1: assert final (EX_out == 3'b001);
        else if (opcode == LUI)
            cu_EX_out2: assert final (EX_out == 3'b010); 
        else if (opcode == MFC0)
            cu_EX_out3: assert final (EX_out == 3'b011); 
        else if ((opcode == R_TYPE) && (func == MFHI))
            cu_EX_out4: assert final (EX_out == 3'b100); 
        else if ((opcode == R_TYPE) && (func == MFLO))
            cu_EX_out5: assert final (EX_out == 3'b101); 
        else 
            cu_EX_out0: assert final (EX_out == 2'b00);
    end

    always_comb begin
        if ((opcode == R_TYPE) && (!(func inside {[JR:DIVU]})))
            cu_Extend_logic1: assert final (Extend_logic == 2'b01);
        else if (opcode == LUI)
            cu_Extend_logic2: assert final (Extend_logic == 2'b10); 
        else 
            cu_Extend_logic0: assert final (Extend_logic == 2'b00);
    end

    always_comb begin
        if (((opcode == R_TYPE) && (func == ADD)) || (opcode inside {ADDI, [LB:SW]}))
            cu_ALU_control1: assert final (ALU_control == ADD_sign_a);
        else if (((opcode == R_TYPE) && (func == ADDU)) || (opcode == ADDIU))
            cu_ALU_control2: assert final (ALU_control == ADD_UN_a);
        else if (((opcode == R_TYPE) && (func == SLT)) || (opcode == SLTI))
            cu_ALU_control3: assert final (ALU_control == less_sign_a);
        else if (((opcode == R_TYPE) && (func == SLTU)) || (opcode == SLTIU))
            cu_ALU_control4: assert final (ALU_control == less_un_a);
        else if (((opcode == R_TYPE) && (func == AND)) || (opcode == ANDI))
            cu_ALU_control5: assert final (ALU_control == AND_a);
        else if (((opcode == R_TYPE) && (func == OR)) || (opcode == ORI))
            cu_ALU_control6: assert final (ALU_control == OR_a);
        else if (((opcode == R_TYPE) && (func == XOR)) || (opcode == XORI))
            cu_ALU_control7: assert final (ALU_control == XOR_a);
        else if ((opcode == R_TYPE) && (func inside {SLL, SLLV}))
            cu_ALU_control8: assert final (ALU_control == SHIFT_LIFT_a);
        else if ((opcode == R_TYPE) && (func inside {SRL, SRLV}))
            cu_ALU_control9: assert final (ALU_control == SHIFT_RIGHT_a);
        else if ((opcode == R_TYPE) && (func inside {SRA, SRAV}))
            cu_ALU_control10: assert final (ALU_control == SHIFT_ARH_a);
        else if ((opcode == R_TYPE) && (func == SUB))
            cu_ALU_control11: assert final (ALU_control == SUB_SIGN_a);
        else if ((opcode == R_TYPE) && (func == SUBU))
            cu_ALU_control12: assert final (ALU_control == SUB_UN_a);
        else if ((opcode == R_TYPE) && (func == NOR))
            cu_ALU_control13: assert final (ALU_control == NOR_a);
        else 
            cu_ALU_control0: assert final (ALU_control == NOP_a);
    end

    always_comb begin
        if (opcode inside {LB, SB})
            cu_S_type1: assert final (S_type == 1);
        else if (opcode inside {LH, SH})
            cu_S_type2: assert final (S_type == 2); 
        else if (opcode == LBU)
            cu_S_type3: assert final (S_type == 3); 
        else if (opcode == LHU)
            cu_S_type4: assert final (S_type == 4); 
        else 
            cu_S_type0: assert final (S_type == 0); 
    end


        always_comb begin
            if ((opcode == R_TYPE) && (func == MULT)) 
                cu_MUL_control1: assert final (MUL_control == 1);
            else if ((opcode == MUL) && (func == 2)) 
                cu_MUL_control2: assert final (MUL_control == 2); 
            else if ((opcode == R_TYPE) && (func == MULTU)) 
                cu_MUL_control3: assert final (MUL_control == 3); 
            else if ((opcode == R_TYPE) && (func == MFHI)) 
                cu_MUL_control4: assert final (MUL_control == 4); 
            else if ((opcode == R_TYPE) && (func == MTHI)) 
                cu_MUL_control5: assert final (MUL_control == 5); 
            else if ((opcode == R_TYPE) && (func == MTLO)) 
                cu_MUL_control6: assert final (MUL_control == 6); 
            else if ((opcode == R_TYPE) && (func == MFLO)) 
                cu_MUL_control7: assert final (MUL_control == 7); 
            else if ((opcode == R_TYPE) && (func == DIV)) 
                cu_MUL_control8: assert final (MUL_control == 8); 
            else if ((opcode == R_TYPE) && (func == DIVU)) 
                cu_MUL_control9: assert final (MUL_control == 9); 
            else 
                cu_MUL_control0: assert final (MUL_control == 0); 
        end
    `endif
endmodule