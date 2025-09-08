module MUL_REG (
    input clk , rst ,
    input Write_lo , Write_hi ,
    input [63:0] data_in ,
    output [63:0] data_out
);

    reg [31:0] Reg [1:0] ;
always @(posedge clk or negedge rst) begin
    if(!rst) begin
        Reg[0] <= 0 ; // LO
        Reg[1] <= 0 ; // HI
    end
    else if(Write_lo && Write_hi) begin
        Reg[0] <= data_in[31:0] ; // LO
        Reg[1] <= data_in[63:32] ; // HI
    end
    else if(Write_lo) begin
        Reg[0] <= data_in[31:0] ; // LO
    end
    else if (Write_hi) begin
        Reg[1] <= data_in[31:0] ; // HI
    end
end

assign data_out = {Reg[1],Reg[0]};
    
endmodule