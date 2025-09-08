module HAZARD_UNITE (
    input [4:0] RsE , RtE , WriteRegM , WriteRegW ,
    input RegWriteW , RegWriteM , Jump, // DataHazard
    input MUL_EN , MUL_DONE , divide_by_zero ,BRANCH_PredectD, UNKNOWN, // MUL_DIV Hazard
    input [2:0] MemToRegE , MemToRegM , //load
    input RegWriteE , // load
    input [4:0] RsD , RtD ,// load
    input BranchD , OverFlow, // Branch 
    input [4:0] WriteRegE , // Branch
    
    output logic  ForwardBD ,ForwardAD,
    output logic [1:0] ForwardAE , ForwardBE ,
    output logic StallF , StallD , StallE ,FlushE , FlushM  
);
    logic Load , Load_stall , BranchStall_1 , BranchStall_2 , BranchStall , MULL_stall;
    // Forward AE , BE

    always @(*) begin
        if( (RsE != 0) && (RsE == WriteRegM) && RegWriteM) 
            ForwardAE = 2'b10 ;
        else if ((RsE != 0) && (RsE == WriteRegW) && RegWriteW) 
            ForwardAE = 2'b01 ;
        else begin
            ForwardAE = 2'b00 ;
        end
    end

    always @(*) begin
        if( (RtE != 0) && (RtE == WriteRegM) && RegWriteM) 
            ForwardBE = 2'b10 ;
        else if ((RtE != 0) && (RtE == WriteRegW) && RegWriteW) 
            ForwardBE = 2'b01 ;
        else begin
            ForwardBE = 2'b00 ;
        end
    end

    // Forward AD , BD 

    assign ForwardAD = ((RsD != 0) && (RsD == WriteRegM) && (RegWriteM));
    assign ForwardBD = ((RtD != 0) && (RtD == WriteRegM) && RegWriteM);
  
    // For load 

    assign Load = ((MemToRegE == 3'b000) && (RegWriteE == 1));
    assign Load_stall = ((RsD ==RtE) || (RtD == RtE)) && Load ;

    // For Branch

    assign BranchStall_1 = ((((BranchD^BRANCH_PredectD) || Jump) && RegWriteE && ((WriteRegE == RsD) || (WriteRegE == RtD))));
    assign BranchStall_2 = ((((BranchD^BRANCH_PredectD) || Jump) && RegWriteM && ((WriteRegM == RsD) || (WriteRegM == RtD)))) || Load;
    assign BranchStall = BranchStall_1 || BranchStall_2 ;

    // For MUL 

    assign MULL_stall = ((MUL_DONE == 0));


    // StallF , StallD

    assign StallF = Load_stall || BranchStall || MULL_stall ;
    assign StallD = Load_stall || BranchStall || MULL_stall ;
    assign FlushE = Load_stall || BranchStall || OverFlow  || UNKNOWN;

    assign StallE = MULL_stall;
    assign FlushM = MULL_stall || OverFlow || UNKNOWN;



    ///////////////////////// Assertions /////////////////////////
    `ifdef HU_SIM
        always_comb begin 
            if( (RsE != 0) && (RsE == WriteRegM) && RegWriteM) 
                forwardAE2_a: assert final (ForwardAE == 2'b10);
            else if ((RsE != 0) && (RsE == WriteRegW) && RegWriteW) 
                forwardAE1_a: assert final (ForwardAE == 2'b01);
            else 
                forwardAE0_a: assert final (ForwardAE == 2'b00);
        end

        always_comb begin 
            if( (RtE != 0) && (RtE == WriteRegM) && RegWriteM) 
                forwardBE2_a: assert final (ForwardBE == 2'b10);
            else if ((RtE != 0) && (RtE == WriteRegW) && RegWriteW) 
                forwardBE1_a: assert final (ForwardBE == 2'b01);
            else 
                forwardBE0_a: assert final (ForwardBE == 2'b00);
        end

        always_comb begin 
            ForwardAD_a: assert final (ForwardAD == ((RsD != 0) && (RsD == WriteRegM) && (RegWriteM)));
        end

        always_comb begin 
            ForwardBD_a: assert final (ForwardBD == ((RtD != 0) && (RtD == WriteRegM) && RegWriteM));
        end

        always_comb begin 
            Load_a: assert final (Load == ((MemToRegE == 2'b00) && RegWriteE));
        end

        always_comb begin 
            Load_stall_a: assert final (Load_stall == (((RsD == RtE) || (RtD == RtE)) && Load));
        end

        always_comb begin 
            mul_stall_a: assert final (MULL_stall == (MUL_EN && (~MUL_DONE)));
        end

        always_comb begin 
            BranchStall_a: assert final (BranchStall == ((BranchD || Jump) && 
            ((RegWriteE && ((WriteRegE == RsD) || (WriteRegE == RtD))) ||
            Load && RegWriteM && ((WriteRegM == RsD) || (WriteRegM == RtD)))));
        end

        always_comb begin 
            stallF_a: assert final (StallF == (Load_stall || BranchStall || MULL_stall));
        end

        always_comb begin 
            StallD_a: assert final (StallD == (Load_stall || BranchStall || MULL_stall));
        end

        always_comb begin 
            FlushE_a: assert final (FlushE == (Load_stall || BranchStall || OverFlow || divide_by_zero));
        end

        always_comb begin 
            StallE_a: assert final (StallE == MULL_stall);
        end

        always_comb begin 
            FlushM_a: assert final (FlushM == (MULL_stall || OverFlow || divide_by_zero));
        end
    `endif
endmodule