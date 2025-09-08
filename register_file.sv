module register_file (
    input clk, rst, WE,
    input [4:0] RA1, RA2, WA,
    input [31:0] WD,
    output logic [31:0] RD1,RD2 ,test
);
    // Register file
    reg [31:0] reg_file [0:31];

    // Writing
    integer i;
    always @(negedge clk ) begin
        if (!rst) begin
            for (i = 0; i < 32; i = i + 1) 
                reg_file[i] <= 0;
        end
        else if (WE && (WA != 5'd0))
            reg_file[WA] <= WD;
    end

    // Reading 
    always_comb
         begin
            RD1 = reg_file[RA1] ;
            RD2 = reg_file[RA2] ;
            test = reg_file[16];
    end
endmodule