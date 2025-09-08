module instr_mem #(parameter MEM_DEPTH = 5*1024)(
    input [31:0] PC, W_Data ,
    input WE ,clk,rst,
    output[31:0] RD 
);

logic [15:0] Addr ;
assign Addr = PC[15:0] ;
   (* ram_style="distributed" *)
    reg [7:0] I_MEM [0:(MEM_DEPTH-1)];
   initial begin
    $readmemh("Program1_Machine_Code.dat", I_MEM, 0);

   end
     always @(posedge clk) begin
        if (WE)
            I_MEM[Addr] <= W_Data;
    end
    
    assign RD = {I_MEM[Addr+3], I_MEM[Addr+2], I_MEM[Addr+1], I_MEM[Addr]};
endmodule


