
module DRUMk_16_s (a, b, r);

input [31:0] a;
input [31:0] b;
output [63:0] r;




wire [31:0] a_temp;
wire [31:0] b_temp;
wire out_sign;
wire [63:0] r_temp;

assign a_temp=(a[31]==1'b1)? ~a:a;
assign b_temp=(b[31]==1'b1)? ~b:b;

assign out_sign=a[31] ^ b[31];

dsmk_mn  U1 (.a(a_temp), .b(b_temp), .r(r_temp));

assign r=(out_sign)?~r_temp:r_temp;

endmodule

