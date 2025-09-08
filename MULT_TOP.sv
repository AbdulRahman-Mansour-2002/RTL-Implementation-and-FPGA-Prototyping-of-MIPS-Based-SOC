module MUL_top (
    input clk , rst , 
    input [3:0] MUL_FUNC ,
    input logic signed [31:0] A, B ,
    output logic signed [31:0] MUL_OUT ,
    output logic done , en ,divide_by_zero,
    output logic signed [31:0] HI , LO
);

logic mul_done , mul_enable , write_lo , write_h  , wr_h , wr_lo , dev_en , div_done  ;
logic [31:0] div_lo , div_hi ;
logic [63:0] MUL_result ;
logic [63:0] reg_in ;
logic [1:0] funct , sel;


MUL_CONTROL CTRL (.MUL_FUNC(MUL_FUNC), .mul_en(mul_enable), .write_lo(write_lo) ,
                    
                  .write_h(write_h) , .sel(sel) , .funct(funct) , .dev_en(dev_en)
    ) ;

MUL_REG MUL_Reg_file (.clk(clk) , .rst(rst), .Write_lo(wr_lo), 
                            
                       .Write_hi(wr_h) , .data_in(reg_in) , .data_out({HI,LO})
    );




assign mul_done = 1 ;
DRUMk_16_s utt(.a(A) , .b(B) , .r(MUL_result) );
/*

div divider (.clk(clk) , .rst(rst) , .start(dev_en) ,.ack(div_done),
.dbz(divide_by_zero),  .a(A), .b(B) ,.quo(div_lo) , .rem(div_hi) );

*/
logic log1 , log2 , log3 ;

assign log1 = ((~mul_enable)& (~mul_done)) ; // &(~div_done)& (~dev_en)
assign log2 = ((~mul_enable)& (~mul_done)) ; //&(div_done)& (dev_en)
assign log3 = ((mul_enable)& (mul_done)) ;  // &(~div_done)& (~dev_en)


assign wr_lo = (write_lo && (log1 || log2 || log3) );

assign wr_h = (write_h && (log1 || log2 || log3)  );

always_comb begin

    case(sel) 
        2'b00 : reg_in = {{32{A[31]}}, A[31:0]} ;
        2'b01 : reg_in = MUL_result ;
        //2'b10 : reg_in = {div_hi, div_lo} ;
        default : reg_in = 0 ;
       endcase
end

assign MUL_OUT = MUL_result[31:0] ;
assign done = mul_done ; //|| div_done 
assign en = mul_enable  ; //||dev_en

    
endmodule