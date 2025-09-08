package shared_pkg;
    // Parameters
    localparam D_MEM_W      = 1024*4;    
    localparam I_MEM_W      = 1024*3;    
    localparam REG_W        = 5;
    localparam WIDTH        = 32;
    localparam OPCODE       = 6 ;
    localparam IMM_JUMP     = 26;
    localparam IMM_BR_LD_SW = 16;
    localparam FUNCT        = 6;
    localparam SHAMT        = 5;
    localparam N_INSTR      = 650; // Number of instructions per program
    localparam FUNCTR_N     = 22;
    localparam USED_REG     = 18;
    localparam EXP_START    = 700;
    localparam EXP_END      = 702;


    // enums
    typedef enum bit [(OPCODE-1):0] {R_TYPE, BLTZ, J, JAL, BEQ, BNE, BLEZ, BGTZ, ADDI, ADDIU, SLTI, SLTIU,
     ANDI, ORI, XORI, LUI, MFC0, MUL = 28, LB = 32, LH, LW = 35, LBU, LHU, SB = 40, SH, SW = 43} opcode_e;
    typedef enum bit [(FUNCT-1):0] {SLL, SRL = 2, SRA, SLLV, SRLV = 6, SRAV, JR, JALR, MFHI = 16, MTHI, MFLO,
     MTLO, MULT = 24, MULTU, DIV, DIVU, ADD = 32, ADDU, SUB, SUBU, AND, OR, XOR, NOR, SLT = 42, SLTU} functR_e;
    
    // Arrays
    const functR_e functR_arr[] = {SLL, SRL, SRA, SLLV, SRLV, SRAV, MFHI, MTHI, MFLO, MTLO, MULT,
     MULTU, ADD, ADDU, SUB, SUBU, AND, OR, XOR, NOR, SLT, SLTU};
    const bit [(WIDTH-1):0] exp_arr[] = {32'h40076800, 32'h40197000, 32'h03200008}; 
endpackage