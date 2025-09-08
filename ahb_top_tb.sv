module ahb_top_tb ();

reg hclk ;
reg hresetn ;
reg enable ;
reg [31:0] data_in;


reg write ;
reg [1:0] slave_sel ;
reg [31:0] addr ;

wire [31:0] data_out;
wire [15:0] gpio_outer_world_output ;

initial begin
    start ();
    reset_dut ();
    // slave 1 
    write_dut (2'b00 ,32'd1 ,32'd5);
    read_dut (2'b00 ,32'd1 );

#100

   //  slave 2 
    write_dut (2'b01 ,32'd2 ,32'd11);
   read_dut (2'b01 ,32'd2 );



    // slave 3 
  write_dut (2'b10 ,32'd3 ,32'd17);
  read_dut (2'b10 ,32'd3 );



    // slave 4 
   // write_dut (2'b11 ,32'd4 ,32'd11 ,32'd13);
   // read_dut (2'b11 ,32'd4 );


    #200 
    $stop ;

end

always #5 hclk = ~hclk;

task reset_dut ();
   begin
    @(negedge hclk)
    hresetn = 0 ;
    @(negedge hclk)
    hresetn = 1 ; 
   end
endtask  

task start ();
begin
    hclk <= 0;
    hresetn <= 1'b1;
    enable <= 0;
    data_in <= 32'b0;
    write <= 0;
    slave_sel <= 2'b0; 
end
endtask 

task write_dut ( 
    input [1:0] sel ,
    input [31:0] address ,
    input [31:0] a 
);
begin
    @(negedge hclk)
     slave_sel = sel ;
     enable   = 1'b1 ;
     addr     = address ;

    @(negedge hclk)
    data_in = a;
    write = 1'b1;

    @(negedge hclk)
    enable = 1'b0 ;
end
endtask


task read_dut (
    input [1:0] sel ,
    input [31:0] address 
);
begin 
    @(negedge hclk) 
    enable =1'b1;
    slave_sel =sel ;
    addr = address ;

    @(negedge hclk)
     write = 1'b0 ;

    @(negedge hclk)
     write = 1'b0 ;

    @(negedge hclk)
     write = 1'b0 ;

    @(negedge hclk)
     enable = 1'b0;
end
endtask
ahb_top dut (
    .hclk(hclk),
    .hresetn(hresetn),
    .enable(enable),
    .data_in(data_in),
    .addr(addr),
    .wr(write),
    .slave_sel(slave_sel),
    .hrdata(data_out),
    .gpio_outer_world_output(gpio_outer_world_output)
);
    
endmodule