module mfc0 #(parameter WIDTH = 32) (
	input [WIDTH - 1 :0] Cause ,
	input [WIDTH - 1 :0] EPC ,
	input [$clog2(WIDTH) - 1 :0] rs ,
	input [$clog2(WIDTH) - 1 :0] rd ,
	output reg [WIDTH - 1 :0] C0
	);



always @(*) begin 

	if (rs == 'd0) begin   /// mfc0      
		case (rd) 
			'b01101 : C0 = Cause ;
			'b01110 : C0 = EPC   ;
			default : C0 = 0     ;
		endcase
	end

	else begin
		C0 = 0 ;
	end


end

endmodule 