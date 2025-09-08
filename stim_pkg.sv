package stim_pkg;
    import shared_pkg::*;

    class instr_gen;
        rand opcode_e opcode;
        opcode_e opcode_past;
        rand functR_e funct;
        functR_e funct_past;
        rand bit [(SHAMT-1):0] shamt;
        rand bit [(IMM_JUMP-1):0] imm_j;
        rand bit signed [(IMM_BR_LD_SW-1):0] imm_lsb; // Imm for load, store, and branch
        rand bit [(REG_W-1):0] rd, rs, rt;
        bit [(REG_W-1):0] rd_past, rt_past;
        bit [(WIDTH-1):0] instr;
        bit complete;
        bit [($clog2(N_INSTR)-1):0] sw_cnt;
        bit [($clog2(I_MEM_W)-1):0] instr_cnt;
        bit [($clog2(FUNCTR_N)-1):0] funct_cnt;
        bit [4:0] used_reg [$];
        bit [($clog2(D_MEM_W)-1):0] used_addr [$];
        string instr_s;

        function void pre_randomize();
            if (instr_cnt >= N_INSTR) begin
                this.constraint_mode(0);
                this.rand_mode(0);
            end
        endfunction

        //////////////////////////// Constraints ////////////////////////////
        // opcode 
        /*
            1- first 5 instructions are for initialization for saved registers (addi s1, zero, 5)
            2- last 5 instructions can't be neither jump nor branch
            3- R-type and I-type have more priority over jump and branch 
            4- 32-bit immediate instructions are done in consecutive order (lui + ori)
            5- No load instructions until a store happens
        */
        constraint opcode_c {  
            if (instr_cnt < 5) {
                opcode == ADDI;
            }
            else if (opcode_past == LUI) {
                opcode == ORI;
            }
            else if (sw_cnt != 0) {
                if (instr_cnt >= (N_INSTR - 5))
                    opcode dist {R_TYPE := 100, [ADDI:LUI] := 10, MUL := 1, [LB:SW] := 10};
                else
                    opcode dist {R_TYPE := 100, [ADDI:LUI] := 10, [BLTZ:BGTZ] :/ 5, MUL := 1, [LB:SW] := 10};
            }
            else {
                if (instr_cnt >= (N_INSTR - 5))
                    opcode dist {R_TYPE := 100, [ADDI:LUI] := 10, MUL := 1, [SB:SW] := 10};
                else
                    opcode dist {R_TYPE := 100, [ADDI:LUI] := 10, [BLTZ:BGTZ] :/ 5, MUL := 1, [SB:SW] := 10};
            }
        }
        
        // funct
        /*
            1- If opcode is MUL (28) >> funct = 2
            2- When the instruction is R-type, funct has un-repeated values until all values have been used
        */
        constraint funct_c {  
            if (opcode == R_TYPE) {
                    if (instr_cnt >= (N_INSTR - 5))
                        !(funct inside {[JR:JALR]});
                    else  
                        funct == functR_arr[funct_cnt];
                }
            else if (opcode == MUL)
                funct == 2;
        }

        // shamt
        /*
            IF the instruction isn't a shift instruction >> shamt = 0
        */
        constraint shamt_c {
            if (!((opcode == R_TYPE) && (funct inside {[SLL:SRAV]})))
                shamt == 0;
        }

        // rd, rs, rt
        /*
            1-  first 5 instructions are for initialization for saved registers (addi s1, zero, 5)
            2-  jr and jalr use ra (31) the source operand 
            3-  The saved (S) and temporary (T) registers are the only available registers as an operands
                s in [16:23], t in [8:15] & [24:25] 
            4-  If the instruction is division, we can't use rt as the zero reg
            5-  The register can't be a source if it wasn't a destination first 
            6-  The same register can't be a destination in two consecutive instructions
            7-  Force the address reg of a store instruction to be the zero reg (to ensure that the address is valid)
            8-  32-bit immediate instructions are done in consecutive order (lui + ori)
            9-  If BLTZ, rt is 0/1
            10- If BLEZ or BGTZ, rt is 0
        */
        constraint reg_s { 
            if ((instr_cnt < 5) || (opcode inside {[LB:SW]}) || ((opcode == R_TYPE) && (funct inside {MFHI, MFLO}))) 
                rs == 0;
            else if ((opcode == R_TYPE) && (funct inside {[JR:JALR]})) 
                rs == 31;
            else if ((opcode == MUL) || ((opcode == R_TYPE) && (funct inside {[MULT:DIVU], MTHI, MTLO})))
                rs inside {used_reg};
            else
                rs inside {used_reg, 0};
        }
        constraint reg_t {
            if (instr_cnt == 0)
                rt == 31;
            else if (instr_cnt < 5)
                ((rt inside {[16:23]}) && (rt != rt_past));
            else if (opcode_past == LUI)
                    rt == rt_past;
            else if (opcode inside {[ADDI:LUI], [LB:LHU]}) {
                rt dist {[8:15] := 10, [16:23] := 50, [24:25] := 10};
                if ((opcode_past == R_TYPE) && (!(funct_past inside {[JR:JALR]}))) 
                    (rt != rd_past);
                else if (opcode_past inside {[ADDI:XORI], [LB:LHU]}) 
                        (rt != rt_past);
            }    
            else if (opcode == BLTZ)
                rt inside {[0:1]};
            else if (opcode inside {[BLEZ:BGTZ]})
                rt == 0;
            else if (opcode inside {[SB:SW]})
                rt inside {used_reg};
            else if (opcode == MUL)
                rt inside {used_reg};
            else if (opcode == R_TYPE) {
                if (funct inside {[MULT:DIVU]})
                    rt inside {used_reg};
                else if (funct inside {[MFHI:MTLO]})
                    rt == 0;
                else
                    rt inside {used_reg, 0};
            }
        }
        constraint reg_d {
            if (opcode inside {R_TYPE, MUL}) {
                if ((opcode == R_TYPE) && (funct inside {[JR:JALR]})) 
                    rd == 31;
                else if ((opcode == R_TYPE) && (funct inside {MTHI, MTLO})) 
                    rd == 0;
                else {
                    rd dist {[8:15] := 10, [16:23] := 50, [24:25] := 10};

                    if (opcode_past inside {[ADDI:LUI], [LB:LHU]}) 
                        (rd != rt_past);
                    else 
                        (rd != rd_past);
                }
            }
        }

        //imm_lsb in jr
        constraint jr_bound {
            if (instr_cnt == 0) {
                ((imm_lsb > 9) && (imm_lsb < (N_INSTR-10)));
            }
        }

        // imm_J
        /*
            1- Last 10 instructions can't jump forward and first 10 can't jump backward
            2- address of jump lies in a certain range according to the position of the instruction
        */
        constraint j_bound {
            if (opcode inside {[J:JAL]}) {
                ((imm_j > 9) && (imm_j < (N_INSTR - 10)));
                ((imm_j > (instr_cnt + 5)) || (imm_j < (instr_cnt - 5)));
            }
        }
        
        // Branch
        /*
            1- Last 10 instructions can't branch forward and first 10 can't branch backward
            2- address of branch lies in a certain range according to the position of the instruction
        */
        constraint br_bound {
            if (opcode inside {BLTZ, [BEQ:BGTZ]}) {
                (((imm_lsb + instr_cnt) > 9) && ((imm_lsb + instr_cnt) < (N_INSTR - 10)));
                ((imm_lsb > 5) || (imm_lsb < -5));
            }
        }

        // Load + store
        /*
            1- load instructions should have addresses that have been used to store
            2- store address must lie in a certain range
        */
        constraint valid_addr {
            if (opcode inside {[LB:LHU]})
                imm_lsb inside {used_addr};
            else if (opcode inside {[SB:SW]}) 
                ((imm_lsb >= 0) && (imm_lsb < D_MEM_W));
        }



        //////////////////////////// Post Randomize ////////////////////////////
        function void post_randomize();
            // Full instruction
            if (instr_cnt < N_INSTR) begin
                if (opcode == R_TYPE) begin
                    if (funct == JR)
                        instr = {opcode, rs, 15'b0, funct};
                    else if (funct == JALR) 
                        instr = {opcode, rs, 5'b0, rd, 5'b0, funct};
                    else
                        instr = {opcode, rs, rt, rd, shamt, funct};
                end
                else if (opcode == MUL)
                    instr = {opcode, rs, rt, rd, shamt, 6'h18}; 
                else if (opcode inside {BLTZ, [BEQ:XORI], [LB:SW]})
                    instr = {opcode, rs, rt, imm_lsb};
                else if (opcode == LUI)
                    instr = {opcode, 5'b0, rt, imm_lsb};
                else if (opcode inside {[J:JAL]})
                    instr = {opcode, imm_j};
                else
                    instr = 32'b0;
            end
            else
                if (instr_cnt inside {[EXP_START:(EXP_END)]}) 
                    instr = exp_arr[(instr_cnt-EXP_START)]; 
                else
                    instr = {ADDI, 5'b0, 5'b0, 16'b0}; 

            //////////////////////////////////////////
            if (instr_cnt < N_INSTR) begin
                // Save past values
                opcode_past = opcode;
                funct_past  = funct;
                rd_past     = rd;
                rt_past     = rt;

                // used registers
                if (((opcode == R_TYPE) && (!(funct inside {[JR:JALR]}))) || (opcode == MUL)) begin
                    if (!(rd inside {used_reg, 0, 31})) 
                        used_reg.push_back(rd);
                end
                else if (opcode inside {[ADDI:LUI], [LB:LHU]}) begin
                    if (!(rt inside {used_reg, [0:1], 31})) 
                        used_reg.push_back(rt);
                end

                // Store counter
                if (opcode inside {[SB:SW]})
                    sw_cnt++;
                else if (opcode inside {[LB:LHU]})
                    sw_cnt--;

                // Funct counter
                if ((opcode == R_TYPE) && (instr_cnt < (N_INSTR - 5))) begin
                    if (funct_cnt == (FUNCTR_N - 1))
                        funct_cnt = 0;
                    else
                        funct_cnt++;
                end

                // Used addresses
                if ((opcode inside {[SB:SW]}) && (!(imm_lsb inside {used_addr}))) 
                    used_addr.push_back(imm_lsb);
            end
            else begin
                if (instr_cnt inside {[EXP_START:(EXP_END)]}) begin
                    opcode  = opcode_e'(instr[31:26]);
                    rs      = instr[25:21];
                    rt      = instr[20:16];
                    rd      = instr[15:11];
                    shamt   = instr[10:6];
                    funct   = functR_e'(instr[5:0]);
                    imm_lsb = instr[15:0];
                    imm_j   = instr[25:0];
                end
                else begin // addi $zero, $zero, 0
                    opcode  = ADDI;
                    rs      = 5'b0;
                    rt      = 5'b0;
                    imm_lsb = 5'b0;
                end
            end

            /////////////////////////////////////
            if (opcode == R_TYPE)
                instr_s = $sformatf("%0d- opcode = %0s, funct = %0s, rd = %0d, rs = %0d, rt = %0d, shamt = %0d", 
                 (instr_cnt+1), opcode, funct, rd, rs, rt, shamt);
            else if (opcode == MUL)
                instr_s = $sformatf("%0d- opcode = %0s, funct = %0d, rd = %0d, rs = %0d, rt = %0d, shamt = %0d", 
                 (instr_cnt+1), opcode, 6'h18, rd, rs, rt, shamt);
            else if (opcode inside {BLTZ, [BEQ:SW]})
                instr_s = $sformatf("%0d- opcode = %0s, rs = %0d, rt = %0d, imm = %0d",
                 (instr_cnt+1), opcode, rs, rt, imm_lsb);
            else if (opcode inside {[J:JAL]})
                instr_s = $sformatf("%0d- opcode = %0s, imm = %0d", (instr_cnt+1), opcode, imm_j);

            // Instr_count
            if (instr_cnt < (I_MEM_W/4))
                instr_cnt++;
            else begin
                instr_cnt = 0;
            end
        endfunction

        
        //////////////////////////// Functional Coverage ////////////////////////////
        covergroup cvGrp;
            option.auto_bin_max = 32;

            opcode_cp: coverpoint opcode;
            funct_cp:  coverpoint funct iff (opcode == R_TYPE);

        endgroup


        //////////////////////////// Constructor ////////////////////////////
        function new();
            cvGrp = new;
            opcode_past = ADDI; 
            sw_cnt      = 0;
        endfunction
    endclass
endpackage