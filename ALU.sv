import enums_pkg::*;

module ALU (
    input  alu_e ALU_Control,
    input  logic signed [31:0] A, B,
    output logic signed [31:0] ALU_out ,
    output logic overflow
);
    always_comb begin
        overflow = 0;
        case (ALU_Control)
            NOP_a:         ALU_out = 0;
            ADD_sign_a: begin  
                           ALU_out = A + B;
                           if ((A > 0 && B > 0 && ALU_out < 0) ||  (A < 0 && B < 0 && ALU_out > 0))
                                overflow = 1 ;
                           else 
                                overflow = 0;
                        end

                        
            ADD_UN_a:      ALU_out = $unsigned(A) + $unsigned(B);
            less_sign_a:   ALU_out = A < B ? 1 : 0;
            less_un_a:     ALU_out = $unsigned(A) < $unsigned(B) ? 1 : 0;
            AND_a:         ALU_out = A & B;
            OR_a:          ALU_out = A | B;
            XOR_a:         ALU_out = A ^ B;
            SHIFT_LIFT_a:  ALU_out = B << A[4:0];
            SHIFT_RIGHT_a: ALU_out = B >> A[4:0];
            SHIFT_ARH_a:   ALU_out = B >>> A[4:0];

            SUB_SIGN_a: begin  
                           ALU_out = A - B;
                           if ((A > 0 && B > 0 && ALU_out < 0) || ((B>A  )&& A < 0 && B < 0 && ALU_out > 0))
                                overflow = 1 ;
                           else 
                                overflow = 0;
                        end

            SUB_UN_a:      ALU_out = ($unsigned(A) - $unsigned(B));
            NOR_a:         ALU_out = ~(A | B);

            default: begin      
                          ALU_out = 0; 
                          overflow = 0;
                     end
        endcase
    end

    ///////////////////////// Assertions /////////////////////////
    `ifdef ALU_SIM
        always_comb begin : ALU_control_a
            case (ALU_Control)
                NOP_a:         alu_NOP:           assert final (ALU_out === 0);
                ADD_sign_a:    alu_ADD_sign:      assert final (ALU_out === (A + B));
                ADD_UN_a:      alu_ADD_UN:        assert final (ALU_out === $unsigned(A) + $unsigned(B));
                less_sign_a:   alu_less_sign:     assert final (ALU_out === (A < B));
                less_un_a:     alu_less_un:       assert final (ALU_out === ($unsigned(A) < $unsigned(B)));
                AND_a:         alu_AND:           assert final (ALU_out === (A & B));
                OR_a:          alu_OR:            assert final (ALU_out === (A | B));
                XOR_a:         alu_XOR:           assert final (ALU_out === (A ^ B));
                SHIFT_LIFT_a:  alu_SHIFT_LIFT:    assert final (ALU_out === (A << B[4:0]));
                SHIFT_RIGHT_a: alu_SHIFT_RIGHT:   assert final (ALU_out === (A >> B[4:0]));
                SHIFT_ARH_a:   alu_SHIFT_ARH:     assert final (ALU_out === (A >>> B[4:0]));
                SUB_SIGN_a:    alu_SUB_SIGN:      assert final (ALU_out === (A - B));
                SUB_UN_a:      alu_SUB_UN:        assert final (ALU_out === ($unsigned(A) - $unsigned(B)));
                NOR_a:         alu_NOR:           assert final (ALU_out === (~(A | B)));
                default:       alu_default:       assert final (ALU_out === 0);
            endcase
        end
    `endif
endmodule