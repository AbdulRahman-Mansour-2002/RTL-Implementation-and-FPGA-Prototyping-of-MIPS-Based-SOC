module ahb_multiplexer (
    input [2:0] sel ,


    input [31:0] hrdata_1 ,
    input [31:0] hrdata_2 ,
    input [31:0] hrdata_3 ,
    input [31:0] hrdata_4 ,
    input [31:0] hrdata_5 ,
    
    input hreadyout_1 ,
    input hreadyout_2 ,
    input hreadyout_3 ,
    input hreadyout_4 ,
    input hreadyout_5 ,
    
    
    input hresp_1 ,
    input hresp_2 ,
    input hresp_3 ,
    input hresp_4 ,
    input hresp_5 ,

    output reg [31:0] hrdata ,
    output reg hreadyout ,
    output reg hresp 
);
always @(*) begin
    case (sel)
       2'b000 : begin
            hrdata <= hrdata_1 ;
            hreadyout <= hreadyout_1 ;
            hresp <= hresp_1 ;
       end
       'b001 : begin
            hrdata <= hrdata_2 ;
            hreadyout <= hreadyout_2 ;
            hresp <= hresp_2 ;
       end
       'b010 : begin
            hrdata <= hrdata_3 ;
            hreadyout <= hreadyout_3 ;
            hresp <= hresp_3 ;
       end
       'b011 : begin
            hrdata <= hrdata_4 ;
            hreadyout <= hreadyout_4 ;
            hresp <= hresp_4 ;
       end
       'b100 : begin
            hrdata <= hrdata_5 ;
            hreadyout <= hreadyout_5 ;
            hresp <= hresp_5 ;
       end       
       default : begin
            hrdata <= hrdata_1 ;
            hreadyout <= hreadyout_1 ;
            hresp <= hresp_1 ;
           end
    endcase
    
end
    
endmodule