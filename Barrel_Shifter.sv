module Barrel_Shifter (in_a, count, out_a);
input [5:0]count;
input [11:0]in_a;
output [63:0]out_a;

assign out_a=(in_a<<count);

endmodule