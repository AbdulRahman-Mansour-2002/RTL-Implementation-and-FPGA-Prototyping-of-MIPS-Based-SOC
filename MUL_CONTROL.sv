module MUL_CONTROL (
    input [3:0] MUL_FUNC ,
    output reg mul_en  , write_lo , write_h ,dev_en,
    output logic [1:0] sel ,
    output reg [1:0]  funct 

);

localparam  NOP = 0 ,
            MULT = 1 ,
            MUL  = 2 ,
            MULTU = 3 ,
            MFHI  = 4 ,
            MTHI  = 5 ,
            MTLO  = 6,
            MFLO  = 7 ,
            DIV   = 8 ,
            DIVU  = 9 ;
            
always @(*) begin
    
    case (MUL_FUNC)
    NOP : begin
        mul_en = 0  ;  funct = 2'b00 ;  write_lo = 0 ;
        write_h = 0 ; sel = 0 ; dev_en = 0 ; 
    end

    MULT : begin
        mul_en = 1  ;  funct = 2'b01 ;  write_lo = 1 ;
        write_h = 1 ; sel = 1 ; dev_en = 0 ; 
    end

    MUL : begin
        mul_en = 1  ;  funct = 2'b10 ;  write_lo = 0 ;
        write_h = 0 ; sel = 1 ; dev_en = 0 ; 
    end

    MULTU : begin
        mul_en = 1  ;  funct = 2'b11 ;  write_lo = 1 ;
        write_h = 1 ; sel = 1 ; dev_en = 0 ; 
    end
    MFHI : begin
        mul_en = 0  ;  funct = 2'b00 ;  write_lo = 0 ;
        write_h = 0 ; sel = 0 ; dev_en = 0 ; 
    end

    MTHI : begin
        mul_en = 0  ;  funct = 2'b00 ;  write_lo = 0 ;
        write_h = 1 ; sel = 0 ; dev_en = 0 ; 
    end

    MTLO : begin
        mul_en = 0  ;  funct = 2'b00 ;  write_lo = 1 ;
        write_h = 0; sel = 0 ; dev_en = 0 ; 
    end

    MFLO : begin
        mul_en = 0  ;  funct = 2'b00 ;  write_lo = 0 ;
        write_h = 0 ; sel = 0 ; dev_en = 0 ; 
    end
    
    DIV : begin
        mul_en = 0  ;  funct = 2'b01 ;  write_lo = 1 ; dev_en = 1 ;
        write_h = 1 ; sel =  2; 
    end
    
     DIV : begin
        mul_en = 0  ;  funct = 2'b11 ;  write_lo = 1 ; dev_en = 1 ;
        write_h = 1 ; sel = 2  ;
    end

        default: begin 
            mul_en = 0  ;  funct = 2'b00 ;  write_lo = 0 ;
            write_h = 0 ; sel = 0 ; dev_en = 0 ; 
        end
    endcase
end
    
endmodule