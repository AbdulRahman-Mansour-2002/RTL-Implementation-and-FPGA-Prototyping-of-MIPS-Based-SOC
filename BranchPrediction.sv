module BranchPredictor (
    input clk , rst ,
    input [31:0] PC_IF , target_DE , PC_DE, 
    input Write , Correct_Predect ,

    output logic [31:0] target , 
    output logic Prediction , Valid

);

localparam  ADDR_WIDTH = 32,
            DATA_WIDTH = 59,
            BUFFER_SIZE = 64,
            INDEX_SIZE = $clog2(BUFFER_SIZE),
            TAG_SIZE = ADDR_WIDTH - INDEX_SIZE - 2;

localparam  StrongNotTaken = 0 ,
            WeakNotTaken   = 1 ,
            WeakTaken      = 2 ,
            StrongTaken    = 3  ;

            
(* ram_style="distributed" *)
reg [DATA_WIDTH-1:0] BUFFER [0:(BUFFER_SIZE-1)];

logic [1:0]  next_state ;
logic [TAG_SIZE-1 : 0] tag_de , tag_if , tag ;
logic [INDEX_SIZE-1 : 0] index_de , index_if;
logic [DATA_WIDTH-1:0] read_data;
logic [31:0] target_if ;
logic [1:0] Pred ;


assign {tag_de, index_de} = PC_DE[31:2];

integer i;
always_ff @(posedge clk , negedge rst) begin
    if (!rst) begin
        for (i = 0; i < BUFFER_SIZE; i=i+1) begin
            BUFFER[i] <= {{57{1'b0}} , 2'b01};
        end
    end
    else if (Write) begin
        BUFFER[index_de] <= {1'b1,tag_de,target_DE,next_state};
    end

end

assign {tag_if, index_if} = PC_IF[31:2] ;

assign {Valid ,tag,target,Pred } = BUFFER[index_if] ; 
always_comb begin
    if(Valid && (tag_if ==tag )) begin
        Prediction = Pred[1] ;
    end
    else begin
        Prediction = 0 ;
    end
end


always_comb begin 
    next_state = BUFFER[index_de][1:0] ;
    if(Write) begin
        case (BUFFER[index_de][1:0])

        StrongNotTaken : begin if (Correct_Predect)
                                    next_state <= WeakNotTaken ;
                                else
                                    next_state <= StrongNotTaken ;
                         end

        WeakNotTaken : begin if (Correct_Predect)
                            next_state <= WeakTaken ;
                        else
                            next_state <= StrongNotTaken ;
                end

        WeakTaken : begin if (Correct_Predect)
                    next_state <= StrongTaken ;
                else
                    next_state <= WeakNotTaken ;
         end

         StrongTaken : begin if (Correct_Predect)
                                next_state <= StrongTaken ;
                            else
                                next_state <= WeakTaken ;
                    end   
            default: begin
                next_state <= WeakNotTaken ;
            end
        endcase
    end
end

    
endmodule