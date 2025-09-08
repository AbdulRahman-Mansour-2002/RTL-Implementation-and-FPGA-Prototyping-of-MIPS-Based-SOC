module WRSTAGE (
    input logic clk , rst ,
    input logic [31:0] ReadDataM  , PC_PlsM ,MULoutM, AluoutM , SignExxM,C0M ,LOM , HIM, WriteDataM,
    input logic [4:0] WriteRegM ,
    input logic [2:0]  MemToRegM , 
    input logic RegWriteM , 

    output logic RegWriteW , 
    output logic [31:0] Data , HWDATA ,
    output logic [4:0] WriteRegW

);

    logic [31:0]  MULoutW ,AluoutW , SignExxW,  PC_PlsW , C0W , HIW ,LOW; //ReadDataW
    logic [2:0]  MemToRegW ;

    always_ff @(posedge clk or negedge rst) begin
        if(!rst) begin
          //  ReadDataW <= 0 ;
            MULoutW   <= 0 ;
            AluoutW <= 0 ;
            SignExxW <=0 ;
            PC_PlsW   <= 0 ;
            MemToRegW <= 0 ;
            RegWriteW <= 0 ;
            WriteRegW <= 0 ;
            C0W <= 0 ;
            LOW <= 0 ;
            HIW <= 0 ;
            HWDATA <= 0 ;
        end
        else begin
           // ReadDataW <= ReadDataM ;
             MULoutW   <= MULoutM ;
             AluoutW <= AluoutM ;
             SignExxW <= SignExxM ;
            PC_PlsW   <= PC_PlsM ;
            MemToRegW <= MemToRegM ;
            RegWriteW <= RegWriteM ;
            WriteRegW <= WriteRegM ;
            C0W <= C0M ;
            LOW <= LOM ;
            HIW <= HIM ;
            HWDATA <= WriteDataM ;
        end
    end

    always_comb begin
        case (MemToRegW)
            3'b000 : Data = ReadDataM ;
            3'b001 : Data = AluoutW ;
            3'b010 : Data = MULoutW ;
            3'b011 : Data = SignExxW ;
            3'b100 : Data = PC_PlsW ;
            3'b101 : Data = C0W ;
            3'b110 : Data = HIW ;
            3'b111 : Data = LOW ;
            default: begin
                Data = 0 ;
            end
        endcase
    end
    
endmodule