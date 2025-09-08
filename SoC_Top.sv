module SoC_Top (
    input HCLK ,
    input HRESETn 

);

    logic [31:0] HRDATA , HWDATA , HADDR ;
    logic HWRITE ;
MIPS MIPS_TOP ( 
    .clk(HCLK) ,
    .rst (HRESETn) ,
    .WE(0) ,
    .W_Data(0) ,
    .HRDATA(HRDATA) ,
    .HWDATA(HWDATA) ,
    .HADDR(HADDR) ,
    .HWRITE(HWRITE)
) ;

ahb_top ahb_top_utt (
    .hclk(HCLK) ,
    .hresetn(HRESETn) ,
    .enable(1) ,
    .data_in(HWDATA) ,
    .addr(HADDR) ,
    .wr(HWRITE),
    .hrdata(HRDATA)

);
    
endmodule