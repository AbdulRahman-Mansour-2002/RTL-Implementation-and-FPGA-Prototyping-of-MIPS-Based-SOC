module MUX3 (
    input [31:0] in0 , in1 , in2 ,
    input [1:0] sel ,
    output reg [31:0] out 
);
    always @(*) begin
        case (sel)
           2'b00 : out = in0;
           2'b01 : out = in1;
           2'b10 : out = in2;
            default: out = 0;
        endcase
    end



  ///////////////////////// Assertions /////////////////////////
	`ifdef MUX3_SIM
        always_comb begin 
            mux3_a: assert final (((sel == 2'b00) && (out == in0)) || ((sel == 2'b01) && (out == in1)) ||
             ((sel == 2'b11) && (out == in2)) || (out == 0));
        end
    `endif  
endmodule