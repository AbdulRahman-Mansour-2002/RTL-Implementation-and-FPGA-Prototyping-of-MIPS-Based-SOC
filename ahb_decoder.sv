module ahb_decoder (
    input [2:0] sel ,
    output reg hsel_1 ,
    output reg hsel_2 ,
    output reg hsel_3 ,
    output reg hsel_4 ,
    output reg hsel_5 
);

always @(*)
    begin 
        hsel_1 = 1'b0 ;
        hsel_2 = 1'b0 ;
        hsel_3 = 1'b0 ;
        hsel_4 = 1'b0 ;
        hsel_5 = 1'b0 ;
        case (sel)
            'b000: hsel_1 = 1'b1 ;
            'b001: hsel_2 = 1'b1 ;
            'b010: hsel_3 = 1'b1 ;
            'b011: hsel_4 = 1'b1 ;
            'b100: hsel_5 = 1'b1 ;
            default: begin
                        hsel_1 = 1'b0 ;
                        hsel_2 = 1'b0 ;
                        hsel_3 = 1'b0 ;
                        hsel_4 = 1'b0 ;
                        hsel_5 = 1'b0 ;
            end
        endcase
end
    
endmodule