package enums_pkg;
    typedef enum logic [5:0] {R_TYPE, BLTZ, J, JAL, BEQ, BNE, BLEZ, BGTZ, ADDI, ADDIU, SLTI, SLTIU,
     ANDI, ORI, XORI, LUI,MFC0, MUL = 28, LB = 32, LH, LW = 35, LBU, LHU, SB = 40, SH, SW = 43} opcode_e;

    typedef enum logic [5:0] {SLL, SRL = 2, SRA, SLLV, SRLV = 6, SRAV, JR, JALR, MFHI = 16, MTHI, MFLO,
     MTLO, MULT = 24, MULTU, DIV, DIVU, ADD = 32, ADDU, SUB, SUBU, AND, OR, XOR, NOR, SLT = 42, SLTU} functR_e;

    typedef enum logic [3:0] {NOP_a, ADD_sign_a, ADD_UN_a, less_sign_a, less_un_a, AND_a, OR_a, XOR_a, SHIFT_LIFT_a,
     SHIFT_RIGHT_a, SHIFT_ARH_a, SUB_SIGN_a, SUB_UN_a, NOR_a} alu_e;
endpackage