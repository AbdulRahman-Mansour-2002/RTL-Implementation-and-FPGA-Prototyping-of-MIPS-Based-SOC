module ahb_slave (
    input  hclk ,
    input  hresetn,
    input  hsel,
    input  [31:0] haddr,
    input hwrite,
    input  [2:0] hsize ,
    input  [2:0] hburst ,
    input  [1:0] htrans ,
    input [31:0] hwdata ,
    input hready ,


    output reg  hreadyout ,
    output reg hresp,
    output reg  [31:0] hrdata
);
reg [31:0]  mem [31:0] ;
reg [4:0] waddr;
reg [4:0] raddr;


reg [1:0] current_state;
reg [1:0] next_state;

parameter  idle = 2'b00;
parameter   s1 = 2'b01;
parameter   s2 = 2'b10;
parameter   s3 = 2'b11;


reg single_flag ;
reg incr_flag   ;
reg incr4_flag ;
reg incr8_flag ;
reg wrap_flag ;
reg wrap4_flag ;
reg wrap8_flag ;
reg incr16_flag ;
reg wrap16_flag ;

always @(posedge hclk or negedge hresetn) begin
    if (!hresetn)
        begin 
            current_state <= idle;
        end
    else 
        begin 
            current_state <= next_state ;
        end  
end

always @(posedge hclk) begin
    case (current_state)
        idle : begin 
                 single_flag = 1'b0  ;
                 incr_flag = 1'b0 ;
                 incr4_flag = 1'b0 ;
                 incr8_flag = 1'b0 ;
                 wrap_flag = 1'b0 ;
                 wrap4_flag = 1'b0 ;
                 wrap8_flag = 1'b0 ;
                 incr16_flag = 1'b0 ;
                 wrap16_flag = 1'b0  ;
                 if(hsel == 1'b1)
                 begin
                    next_state = s1 ;
                 end
                 else 
                 begin
                    next_state = idle ;
                 end
        end
        
        s1 : begin
                 single_flag = 1'b0  ;
                 incr_flag = 1'b0 ;
                 wrap4_flag = 1'b0 ;
                 wrap8_flag = 1'b0 ;
                 wrap16_flag = 1'b0  ;
                 incr4_flag = 1'b0 ;
                 incr8_flag = 1'b0 ;
                 incr16_flag = 1'b0 ;
            case (hburst)
               3'b000 : single_flag = 1'b1 ;
               3'b001 : incr_flag = 1'b1 ;
               3'b010 : wrap4_flag = 1'b1 ;
               3'b011 : incr4_flag = 1'b1 ;
               3'b100 : wrap8_flag = 1'b1 ;
               3'b101 : incr8_flag = 1'b1 ;
               3'b110 : wrap16_flag = 1'b1 ;
               3'b111 : incr16_flag = 1'b1 ; 
            endcase
            if (hwrite == 1'b1)// && hready == 1'b1)
               next_state = s2 ;
            else if (hwrite == 1'b0) // && hready == 1'b1)
               next_state = s3 ;
            else 
               next_state = s1 ;
        end
        // write :  
    s2 : begin
        case (hburst)
           3'b000 : begin
            if (hsel) 
            begin 
                next_state = s1 ;
            end
            else 
            begin
                next_state = idle ;
            end
           end
           3'b001 : begin
              next_state = s2 ; 
           end
           3'b010 : begin
              next_state = s2 ; 
           end
           3'b011 : begin
              next_state = s2 ; 
           end
           3'b100 : begin
              next_state = s2 ; 
           end
           3'b101 : begin
              next_state = s2 ; 
           end
           3'b110 : begin
              next_state = s2 ; 
           end
           3'b111 : begin
              next_state = s2 ; 
           end
        endcase
    end
    s3 : begin
        case (hburst)
           3'b000 : begin
            if (hsel)
                next_state = s1 ;
            else
                next_state = idle ;
           end
            default:next_state = s3 ; 
    endcase

    end
    default:next_state = idle ;       
    endcase  
end

always @(posedge hclk) begin
    if (!hresetn)
    begin
        hreadyout <= 1'b0 ;
        hresp     <= 1'b0 ;
        hrdata    <= 1'b0 ;
        waddr    <= waddr ;
        raddr    <= raddr ;
    end
    else 
    begin
        hreadyout <= 1'b0 ;
        hresp     <= 1'b0 ;
        hrdata    <= hrdata ;
        waddr    <= waddr ;
        raddr    <= raddr ;
        case (current_state)  
           idle : begin
                    hreadyout <= 1'b0 ;
                    hresp     <= 1'b0 ;
                    hrdata    <= hrdata ;
                    waddr    <= waddr ;
                    raddr    <= raddr ;
           end
           s1 : begin
                    hreadyout <= 1'b0 ;
                    hresp     <= 1'b0 ;
                    hrdata    <= hrdata ;
                    waddr    <= haddr ;
                    raddr    <= haddr ;
           end
           // wite 
           s2 : begin
                case ({single_flag ,incr_flag,wrap4_flag,incr4_flag,wrap8_flag,incr8_flag,wrap16_flag,incr16_flag})

                8'b1000_0000    : begin
                    hreadyout <= 1'b1  ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                end
                8'b0100_0000 : begin
                    hreadyout <= 1'b0  ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                    waddr <= waddr + 1'b1 ; //waddr <= waddr + hsize ;
                end 
                // wrap 4 
                8'b0010_0000 : begin 
                    hreadyout <= 1'b1  ;
                    hresp <= 1'b0 ;
                    if (waddr < (haddr+3)) begin
                    mem[waddr] <= hwdata ;
                    waddr <= waddr + 1'b1 ; //waddr <= waddr + hsize ;
                    end
                    else begin   
                      mem[waddr] <= hwdata ;
                      waddr <= haddr ;
                    end
                end
                // incr 4 
                8'b0001_0000 : begin
                    hreadyout <= 1'b1 ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                    waddr <= waddr + 1'b1 ;
                end
                // wrap 8
                8'b0000_1000 : begin
                    hreadyout <= 1'b1  ;
                    hresp <= 1'b0 ;
                    if (waddr < (haddr+7)) begin
                        mem[waddr] <= hwdata ;
                       waddr <= waddr + 1'b1 ; //waddr <= waddr + hsize ;
                    end
                    else begin   
                      mem[waddr] <= hwdata ;
                      waddr <= haddr ;
                    end
                end
                // incr 8
                8'b0000_0100 : begin
                    hreadyout <= 1'b1 ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                    waddr <= waddr + 1'b1 ;
                end
                // wrap 16
                8'b0000_0010 : begin
                    hreadyout <= 1'b1  ;
                    hresp <= 1'b0 ;
                    if (waddr < (haddr+15)) begin
                        mem[waddr] <= hwdata ;
                        waddr <= waddr + 1'b1 ; //waddr <= waddr + hsize ;
                    end
                    else begin   
                        mem[waddr] <= hwdata ;
                        waddr <= haddr ;
                    end
                end
                8'b0000_0001 : begin
                    hreadyout <= 1'b1 ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                    waddr <= waddr + 1'b1 ;
                end
                default : begin
                    hreadyout <= 1'b1  ;
                    hresp <= 1'b0 ;
                    mem[waddr] <= hwdata ;
                end
                endcase
           end
            s3 : begin
                case ({single_flag ,incr_flag,wrap4_flag,incr4_flag,wrap8_flag,incr8_flag,wrap16_flag,incr16_flag})
                // single transfer
                   8'b1000_0000 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        hrdata <= mem[raddr] ;
                    end
                    // incr transfer
                    8'b0100_0000 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        hrdata <= mem[raddr] ;
                        raddr <= raddr + 1'b1 ;

                    end
                    // wrap4 
                    8'b0010_0000 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        if (raddr < (haddr+3)) begin
                            hrdata <= mem[raddr] ;
                            raddr <= raddr + 1'b1 ;
                        end
                        else begin
                            hrdata <= mem[raddr] ;
                            raddr <= haddr ;
                        end
                    end
                    // incr4
                    8'b0001_0000 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        hrdata <= mem[raddr] ;
                        raddr <= raddr + 1'b1 ;
                    end
                    // wrap8
                    8'b0000_1000 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        if (raddr < (haddr+7)) begin
                            hrdata <= mem[raddr] ;
                            raddr <= raddr + 1'b1 ;
                        end
                        else begin
                            hrdata <= mem[raddr] ;
                            raddr <= haddr ;
                        end
                    end
                    // incr8
                    8'b0000_0100 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        hrdata <= mem[raddr] ;
                        raddr <= raddr + 1'b1 ;
                    end
                    // wrap16
                    8'b0000_0010 : 
                    begin
                        hreadyout <= 1'b1  ;
                        hresp <= 1'b0 ;
                        if (raddr < (haddr+15)) begin
                            hrdata <= mem[raddr] ;
                            raddr <= raddr + 1'b1 ;
                        end
                        else begin
                            hrdata <= mem[raddr] ;
                            raddr <= haddr ;
                        end
                    end
                    // incr16
                    8'b0000_0001 : 
                    begin
                        hreadyout <= 1'b1 ;
                        hresp <= 1'b0 ;
                        hrdata <= mem[raddr] ;
                        raddr <= raddr + 1'b1 ;
                    end
                    default: begin
                        hreadyout <= 1'b0 ;
                        hresp <= 1'b0 ;
                        hrdata <= hrdata ;
                        raddr <= raddr  ;
                    end
                endcase
            end
        default: begin 
            hreadyout <= 1'b0 ;
            hresp <= 1'b0 ;
            hrdata <= hrdata ;
            raddr <= raddr  ;
        end
        endcase
    end   
end

    
endmodule