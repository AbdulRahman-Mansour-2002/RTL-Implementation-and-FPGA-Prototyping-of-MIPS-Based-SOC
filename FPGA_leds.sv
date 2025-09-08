module led_blink(
    input clk, rst ,WE,
    input W_Data ,
    output logic [3:0] led
    );

reg [26:0]count;
logic [1:0]  state_nxt ;
logic [31:0] results , W_Data_in;

assign W_Data_in = W_Data + 20 ; 
parameter COUNT_MAX = 'b1011111;
always @(posedge clk) begin

if(count[26:21] == COUNT_MAX) begin //Time is up
    count <= 0;             //Reset count register
    state_nxt <= state_nxt+1;            //Toggle led (in each second)
end else begin
    count <= count + 1;     //Counts 100MHz clock
    end

end

always_comb begin
    case (state_nxt)
        'b00 : begin
            led = results[15:12] ;
        end
        'b01 : begin
            led = results[11:8] ;
        end
        'b10 : begin
            led = results[7:4] ;
        end
        'b11 : begin
            led = results[3:0] ;
        end
        default: begin
            led = 4'b1111 ;
        end
    endcase
end


MIPS mips_top(
    .clk(clk), .rst(~rst), .WE(WE), 
    .W_Data(W_Data_in),
    .test(results)
);

endmodule
