module MIPS_Program1_tb ();
    reg clk, rstn;
    wire [31:0] test_value;

    SoC_Top DUT (.HCLK(clk), .HRESETn(rstn));

    always 
        #1 clk = ~clk;

    initial begin
        clk = 2;    rstn = 0;

        @(negedge clk)  rstn = 1;
        
        repeat (50)  @(negedge clk);

        $display("Test = %0d", test_value);
        $stop;
    end
endmodule