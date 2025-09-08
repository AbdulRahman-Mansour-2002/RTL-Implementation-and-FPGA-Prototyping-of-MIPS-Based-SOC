module div
#(
    parameter                                WIDTH      = 32,
    parameter [(WIDTH)-1:0]              STAGE_LIST    = 32'b00000001_00000001_00000001_00000001
)

// this stage list determines the number of stages and each stage will handl how many bits also determines the number of clock cycles 

(

    input  wire            clk,
    input  wire            rst,

    input  wire [(WIDTH)-1:0]    a,
    input  wire [(WIDTH)-1:0]    b,
    input              start,


    output [(WIDTH)-1:0]    quo,
    output [(WIDTH)-1:0]    rem,
    output                   ack , 
    output dbz 

);

wire internal_start ; 
reg [WIDTH-1 : 0 ]  counter ; 

always @(posedge clk or negedge  rst )
begin
     if (!rst)
     begin
         counter <= 0  ;  
     end
     else if (ack) counter <= 0 ;
     else counter <= counter +start ; 
end 

assign internal_start = (counter==1) ? 1'b1 :1'b0 ; 



    assign dbz = (b==0)&&(internal_start) ;

    reg                     ready    [WIDTH:0];
    reg [(WIDTH)-1:0]      dividend [WIDTH:0];  
    reg [(WIDTH)-1:0]      divisor  [WIDTH:0];
    reg [(WIDTH)-1:0]      quotient [WIDTH:0];     

    always@* begin
        ready[0]    = internal_start;    
        dividend[0] = a;
        divisor[0]  = b;
        quotient[0] = 0;
    end   

    generate
        genvar i;
        for (i=0;i<WIDTH;i=i+1) begin:gen_div

            wire [i:0]     current_dividant  = dividend[i]>>(WIDTH-i-1);
             
            wire [i:0]      current_divisor  = divisor[i];
     
            wire           is_divisable  = (|(divisor[i]>>(i+1))) ? 1'b0 : ( current_dividant >= current_divisor  );
     
            wire [i:0]      temp_remainder  =  is_divisable  ? (current_dividant  - current_divisor ) : current_dividant ;

            wire [WIDTH-1:0] prepared_dividend  = dividend[i]<<(i+1);
            
            wire [WIDTH+i:0] next_dividend  = { temp_remainder ,prepared_dividend }>>(i+1);


            if (STAGE_LIST[WIDTH-i-1]) begin:gen_ff
                always @(posedge clk or negedge  rst)
                begin
                    if (!rst) 
                        begin
                            ready[i+1] <=0 ;
                            dividend[i+1] <=0; 
                            divisor[i+1]  <= 0 ;
                            quotient[i+1] <=0 ;

                        end
                        else begin
                            ready[i+1] <= ready[i];
                            dividend[i+1] <= next_dividend ;
                            divisor[i+1] <= divisor[i];
                            quotient[i+1] <= quotient[i]|(is_divisable <<(WIDTH-i-1));
                        end
                end

            end else begin:gen_comb
                always @* begin
                    ready[i+1]    = ready[i];
                    dividend[i+1] = next_dividend ;
                    divisor[i+1]  = divisor[i];
                    quotient[i+1] = quotient[i]|(is_divisable <<(WIDTH-i-1));                    
                end
            end
        end
    endgenerate

    assign quo = quotient[WIDTH];

    assign rem = dividend[WIDTH];

    assign ack = ready[WIDTH];

endmodule