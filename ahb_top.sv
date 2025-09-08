module ahb_top (
    input hclk ,
    input hresetn ,
    input enable ,
    
    input [31:0] data_in ,
    input [31:0] addr ,
    
    input wr ,
    input [1:0] slave_sel , 
    output [31:0] hrdata ,
    output wire uart_int , gpio_int ,
    output wire [15:0] gpio_outer_world_output 
);



reg [1:0] sel ;
wire [31:0] haddr ;
wire hwrite ;
wire [2:0] hsize ;
wire [2:0] hburst ;
wire [1:0] htrans ;
wire hready ;
wire [31:0] hwdata ;

 always @(*) begin
        if (addr >= 32'hA000_0000 && addr <= 32'hA000_03FF) begin
            sel = 3'b001; // Address is in range 0xA000_0000 to 0xA000_03FF
            haddr = addr - 32'hA000_0000 ;
        end
        else if (addr >= 32'hA000_1000 && addr <= 32'hFFFF_FFFF) begin
            sel = 3'b010; // Address is in range 0xA000_1000 to 0xFFFF_FFFF
            haddr = addr - 32'hA000_1000;
        end
        else if (addr >= 32'hA000_0400 && addr <= 32'hA000_07FF) begin
            sel = 3'b011; // Address is in range 0xA000_1000 to 0xFFFF_FFFF
            haddr = addr - 32'hA000_0400;
        end
        else if (addr >= 32'hA000_0C00 && addr <= 32'hA000_0FFF) begin
            sel = 3'b100; // Address is in range 0xA000_1000 to 0xFFFF_FFFF
            haddr = addr - 32'hA000_0C00;
        end
        else begin
            sel = 3'b000; // Address is out of specified ranges goes to memory 
        end
    end

// slave 1 :
wire [31:0] hrdata_1 ;
wire hreadyout_1;
wire hresp_1;
wire xokay1 ; 

//slave 2 :
wire [31:0] hrdata_2 ;
wire hreadyout_2;
wire hresp_2;

// slave 3 :
wire [31:0] hrdata_3 ;
wire hreadyout_3;
wire hresp_3;

//slave_4
wire [31:0] hrdata_4 ;
wire hreadyout_4;
wire hresp_4;

//slave_4
wire [31:0] hrdata_5 ;
wire hreadyout_5;
wire hresp_5;

// decoder 
wire hsel_1 ;
wire hsel_2 ;
wire hsel_3 ;
wire hsel_4 ;
wire hsel_5 ;

// multiplexer
//wire [31:0] hrdata ;
wire hreadyout    ;
wire hresp        ;
wire gpio_interrupt1 , gpio_interrupt2 ;
wire gpio_interrupt ;
assign gpio_interrupt = gpio_interrupt1 | gpio_interrupt2 ; 


// master :

//ahb_master master (
//    .hclk       (hclk        ),
//    .hresetn    (hresetn     ),
//    .enable     ('b1      ),
//    .data_in    (data_in     ),
//    .addr       (addr        ),
//    .wr         (wr          ),
//    .slave_sel  (sel   ),
//    //.dout     (  data_out  ),
//    .hrdata     (hrdata      ),
//    .hreadyout  (hreadyout   ),
//    .hresp      ( hresp      ),
    
//    // Master-side signals
//    .sel         (sel        ),
//    .haddr       (haddr      ),
//    .hwrite      (hwrite     ),
//    .hsize       (hsize      ),
//    .hburst      (hburst     ),
//    .htrans      (htrans     ),
//    .hready      (hready     ),
//    .hwdata      (hwdata     ) 
//);

// decoder

// 00 hsel1 , 01 hsel2 , 10 hsel3 , 11hsel4 ;  
ahb_decoder decoder (
    .sel         (sel       ),
    .hsel_1      (hsel_1    ),
    .hsel_2      (hsel_2    ),
    .hsel_3      (hsel_3    ),
    .hsel_4      (hsel_4    ),
    .hsel_5      (hsel_5    )
);


    
// slaves :


// Instantiate the ahb_ram module
  ahb_ram u_ahb_ram (
    .HCLK       (hclk),      // Connect to your clock signal
    .HRESETn    (hresetn),   // Connect to your reset signal
    .HSEL       (hsel_1),      // Connect to device select signal
    .HADDR      (addr),     // Connect to address signal
    .HTRANS     ('b10),    // Connect to transfer control signal
    .HSIZE      ('b010),     // Connect to transfer size signal
    .HWRITE     (wr  ),    // Connect to write control signal
    .HWDATA     (data_in),    // Connect to write data signal
    .HREADY     (1),    // Connect to transfer phase done signal
    .HREADYOUT  (hreadyout_1), // Output device ready signal
    .HRDATA     (hrdata_1),    // Output read data
    .HRESP      (hresp_1)     // Output device response (always OKAY)
  );

 



cmsdk_ahb_gpio #(
        .ALTERNATE_FUNC_MASK(16'hFFFF),       // Parameter for alternate function mask
        .ALTERNATE_FUNC_DEFAULT(16'h0000),    // Parameter for default alternate function settings
        .BE(0)                                // Parameter for byte enable
    ) u_cmsdk_ahb_gpio (
        .HCLK(hclk),                               // 1-bit input: System bus clock
        .HRESETn(hresetn),                        // 1-bit input: System bus reset
        .FCLK(hclk),                             // 1-bit input: System bus clock
        .HSEL(hsel_2),                          // 1-bit input: AHB peripheral select
        .HREADY(1),                       // 1-bit input: AHB ready input
        .HTRANS('b10),                        // 2-bit input: AHB transfer type
        .HSIZE('b010),                       // 3-bit input: AHB hsize
        .HWRITE(wr),                        // 1-bit input: AHB hwrite
        .HADDR(addr),                     // 12-bit input: AHB address bus
        .HWDATA(data_in),                  // 32-bit input: AHB write data bus
        .ECOREVNUM('b0),                 // 4-bit input: Engineering-change-order revision bits
        .PORTIN('b0),                   // 16-bit input: GPIO Interface input
        .HREADYOUT(hreadyout_2),       // 1-bit output: AHB ready output to S->M mux
        .HRESP(hresp_2),              // 1-bit output: AHB response
        .HRDATA(hrdata_2),           // 32-bit output: AHB read data bus
        .PORTOUT(gpio_outer_world_output),                 // 16-bit output: GPIO output
        .PORTEN(),                                        // 16-bit output: GPIO output enable
        .PORTFUNC(),                                     // 16-bit output: Alternate function control
        .GPIOINT(gpio_interrupt1),                      // 16-bit output: Interrupt output for each pin
        .COMBINT(gpio_interrupt2)                      // 1-bit output: Combined interrupt
    );



cmsdk_ahb_default_slave u_default_slave (
        .HCLK(hclk),       // 1-bit input: Clock
        .HRESETn(hresetn), // 1-bit input: Reset
        .HSEL(hsel_3),       // 1-bit input: Slave select
        .HTRANS('b10),   // 2-bit input: Transfer type
        .HREADY(hready),   // 1-bit input: System ready

        .HREADYOUT(hreadyout_3), // 1-bit output: Slave ready
        .HRESP(hresp_3)         // 1-bit output: Slave response
    );



// AHB UART inistantiation
AHBUART u_ahbuart (
  // AHB Signals
  .HCLK      (hclk),       // input wire: 1-bit
  .HRESETn   (hresetn),       // input wire: 1-bit
  .HADDR     (addr),      // input wire: 32-bit
  .HTRANS    (2'b10),       // input wire: 2-bit
  .HWDATA    (hwdata),      // input wire: 32-bit
  .HWRITE    (wr),       // input wire: 1-bit
  .HREADY    (hready),       // input wire: 1-bit
  .HREADYOUT (hreadyout_4),       // output wire: 1-bit
  .HRDATA    (hrdata_4),      // output wire: 32-bit
  
  .HSEL      (hsel_4),       // input wire: 1-bit
  
  // Serial Port Signals
  .RsRx      (1'b1),       // input wire: 1-bit
  .RsTx      (),           // output wire: 1-bit (no connection)
  
  // UART Interrupt
  .uart_irq  (uart_int)            // output wire: 1-bit (no connection)
);





AHBTIMER u_ahttimer (
  // Inputs
  .HCLK      (hclk),       // input wire: 1-bit
  .HRESETn   (hresetn),       // input wire: 1-bit
  .HADDR     (haddr),      // input wire: 32-bit
  .HWDATA    (hwdata),      // input wire: 32-bit
  .HTRANS    (htrans),       // input wire: 2-bit
  .HWRITE    (wr),       // input wire: 1-bit
  .HSEL      (hsel_5),       // input wire: 1-bit
  .HREADY    (hready),       // input wire: 1-bit
  
  // Output
  .HRDATA    (hrdata_5),      // output wire: 32-bit
  .HREADYOUT (hreadyout_4),       // output wire: 1-bit
  .timer_irq (gpio_int)        // output reg: 1-bit
);



ahb_slave slave_4 (
    .hclk       (hclk        ),
    .hresetn    (hresetn     ),
    .hsel       (hsel_4      ),
    .haddr      (addr       ),
    .hwrite     (wr          ),
    .hsize      (hsize       ),
    .hburst     (hburst      ),
    .htrans     (htrans      ),
    .hready     (1      ),
    .hwdata     (data_in      ),


    .hrdata     (hrdata_4    ),
    .hreadyout  (hreadyout_4 ),
    .hresp      (hresp_4     )
);

// multiplexer

ahb_multiplexer multiplexer (
    .sel         (sel        ),

    .hrdata_1    (hrdata_1   ),
    .hrdata_2    (hrdata_2   ),
    .hrdata_3    (hrdata_3   ),
    .hrdata_4    (hrdata_4   ),
    .hrdata_5    (hrdata_5   ),

    .hreadyout_1 (hreadyout_1),
    .hreadyout_2 (hreadyout_2),
    .hreadyout_3 (hreadyout_3),
    .hreadyout_4 (hreadyout_4),
    .hreadyout_5 (hreadyout_5),

    .hresp_1     (hresp_1    ),
    .hresp_2     (hresp_2    ),
    .hresp_3     (hresp_3    ),
    .hresp_4     (hresp_4    ),
    .hresp_5     (hresp_5    ),
    
    .hrdata      (hrdata     ),
    .hreadyout   (hreadyout  ),
    .hresp       (hresp      )
);

endmodule