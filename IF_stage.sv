import enums_pkg::*;

module IF_stage (
    input  logic clk , En  , rst , WE,
    input  logic [31:0]  PCBranch , JALR , W_Data , PC_DE ,
    input  logic JJR , Write_prediction , incorrect,
    input  logic Branch_ut_out , OverFlow , UNKNOWN,
    output logic [31:0] PC_Pls4 , instr,PC ,
    output logic Prediction , Valid 
);
    
    logic Jump;
    
    logic [31:0] Prediction_target ; 
    assign Jump = ((instr[31:26] == J) || (instr[31:26] == JAL) ) ? 1 : 0 ;
    logic [27:0] jal ;
    assign jal = {PC_Pls4[31:28] ,instr[25:0], 2'b00 } ;

    always_ff @(posedge clk or negedge rst) begin
        if(!rst) begin 
            PC <=0 ;
        end
        else if (En == 1) begin
            PC <= PC ;
        end
        else begin
            case ({UNKNOWN,Jump,OverFlow,JJR,incorrect,Prediction})
            'b000000 : PC <= PC_Pls4 ;
            'b000001 : PC <= Prediction_target;
            'b000010 : PC <= PCBranch ;
            'b000100 : PC <= JALR;
            'b001000 : PC <= (32'd1000*4);
            'b010000 : PC <= jal;
            'b010010 : PC <= PCBranch;
            'b100000 : PC <= (32'd1000*4);
            default: begin
                PC <= 0 ;
            end
        endcase
        end
    end

    assign PC_Pls4 = PC + 4 ;

    logic [31:0] PC_inst ;

    assign PC_inst = PC_Pls4 - 4 ;


    instr_mem inst_mm ( .PC(PC_inst) , .RD(instr) , .clk(clk), .W_Data(W_Data) , .WE(WE) ) ;




    BranchPredictor ped_utt (
    .clk(clk) , .rst(rst) , .PC_IF(PC) , .target_DE(PCBranch) , .Write(Write_prediction) , .PC_DE(PC_DE),
     .Correct_Predect(Branch_ut_out) , .target(Prediction_target) , .Prediction(Prediction) , .Valid(Valid)
    );


    
endmodule