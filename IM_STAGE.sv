module IMSTAGE (
    input logic clk , rst , CLR , 
    input logic [31:0] MULoutE, AluoutE , SignExxE, WriteDataE ,PC_PlsE ,C0E ,LOE , HIE,
    input logic [4:0] WriteRegE ,
    input logic [2:0] EX_outE ,
    input logic [2:0]  MemToRegE ,
    input logic  MemWriteE, RegWriteE ,
    input logic [2:0] S_typeE ,

    output logic [31:0] MULoutM,AluoutM , SignExxM,  RD , PC_PlsM , test_value , ForwardM,C0M ,LOM , HIM, WriteDataM,
    output logic [4:0] WriteRegM ,
    output logic [2:0]  MemToRegM , 
    output logic RegWriteM , HWRITE
);

    logic [31:0]  RD_out ;
    logic [2:0] S_typeM ;

    logic MemWriteM ;
    logic [2:0] EX_outM ;
    
    

    always_ff @(posedge clk or negedge rst) begin
        if(!rst) begin
            MULoutM <= 0 ;
            AluoutM<=0 ;
            SignExxM<=0;
            WriteRegM <= 0 ;
            MemToRegM <= 0 ;
            //WriteDataM <= 0;
            PC_PlsM    <= 0 ;
            S_typeM <= 0 ;
            MemWriteM <= 0 ;
            RegWriteM <= 0 ;
            EX_outM <= 0 ;
            C0M <= 0 ;
            LOM <= 0 ;
            HIM <= 0;
         end
        else if (CLR) begin
            MULoutM <= 0 ;
            AluoutM<=0 ;
            SignExxM<=0;
            WriteRegM <= 0 ;
            MemToRegM <= 0 ;
           // WriteDataM <= 0;
            PC_PlsM    <= 0 ;
            S_typeM <= 0 ;
            MemWriteM <= 0 ;
            RegWriteM <= 0 ;
            EX_outM <=0 ;
            C0M <= 0;
            LOM <= 0 ;
            HIM <= 0;
         end
        else begin
            MULoutM <= MULoutE ;
            AluoutM<=AluoutE ;
            SignExxM<=SignExxE;
            WriteRegM <= WriteRegE ;
            MemToRegM <= MemToRegE ;
         //   WriteDataM <= WriteDataE;
            PC_PlsM    <= PC_PlsE ;
            S_typeM <= S_typeE ;
            MemWriteM <= MemWriteE ;
            RegWriteM <= RegWriteE ;
            EX_outM <= EX_outE;
            C0M <= C0E ;
            LOM <= LOE ;
            HIM <= HIE;
        end
    end

    assign WriteDataM = WriteDataE;
    reg [3:0] wea ;
    always @(*) begin
        case (S_typeM)
            3'b001, 3'b101:     wea = 4'b0001;      // store byte
            3'b010, 3'b110:     wea = 4'b0011; 
            3'b011:     wea = 4'b1111; // store half word
            default:    wea = 4'b1111;                    // store word
        endcase
    end
    
    logic [15:0] address ;
    logic [31:0] datain ;
    assign address = AluoutM[12:0];
    assign datain = WriteDataM ;
    logic Load ;
    assign Load = ((MemToRegE == 2'b00) && (RegWriteE == 1));
    assign HWRITE = Load ? 0 : 1 ;
    
//            xilinx_bram #(
//            .NB_COL(4),                           // Specify number of columns (number of bytes)
//            .COL_WIDTH(8),                        // Specify column width (byte width, typically 8 or 9)
//            .RAM_DEPTH(9*1024),                     // Specify RAM depth (number of entries)
//            .RAM_PERFORMANCE("LOW_LATENCY"), // Select "HIGH_PERFORMANCE" or "LOW_LATENCY" 
//            .INIT_FILE("")                        // Specify name/location of RAM initialization file if using one (leave blank if not)
//        ) data_mem (
//            .addra(address),     // Address bus, width determined from RAM_DEPTH
//            .dina(datain),       // RAM input data, width determined from NB_COL*COL_WIDTH
//            .clka(clk),       // Clock
//            .wea(wea),         // Byte-write enable, width determined from NB_COL
//            .ena(MemWriteM||Load),         // RAM Enable, for additional power savings, disable port when not in use
//            .douta(RD_out) 
//            // RAM output data, width determined from NB_COL*COL_WIDTH
//        );
    
    assign RD = RD_out ;
    
//   always @(*) begin
//        case (S_typeM)
//            3'b001:         RD = {{24{RD_out[7]}}, RD_out[7:0]};
//            3'b010:         RD = {{16{RD_out[15]}}, RD_out[15:0]};
//            3'b011:         RD = {24'b0, RD_out[7:0]};
//            3'b100:         RD = {16'b0, RD_out[15:0]};
//            default:        RD = RD_out; 
//        endcase
//       end
    

     always_comb begin
        case (EX_outM)
            3'b000 : ForwardM = MULoutM ;
            3'b001 : ForwardM = AluoutM ;
            3'b010 : ForwardM = SignExxM ;
            3'b011 : ForwardM = C0M ;
            3'b100 : ForwardM = HIM ;
            3'b101 : ForwardM = LOM ;
            default: begin
                ForwardM = 0 ;
            end
        endcase
    end
    assign test_value = RD_out;
    
endmodule