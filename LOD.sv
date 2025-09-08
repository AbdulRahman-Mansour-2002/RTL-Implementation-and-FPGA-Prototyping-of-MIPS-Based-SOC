module LOD (in_a, out_a);
input [31:0]in_a;
output reg [31:0]out_a;

integer k,j;
reg [31:0]w;

always @(*)
    begin
        out_a[31]=in_a[31];
        w[31]=in_a[31]?0:1;
        for (k=30;k>=0;k=k-1)
	        begin
	        w[k]=in_a[k]?0:w[k+1];
	        out_a[k]=w[k+1]&in_a[k];
	        end
	end

endmodule