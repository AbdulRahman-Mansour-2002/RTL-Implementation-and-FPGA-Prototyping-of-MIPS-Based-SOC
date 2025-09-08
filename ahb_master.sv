module ahb_master (
    input hclk,
    input hresetn,
    input [31:0] data_in,
    input [31:0] addr,
    input wr,
    input enable,
    input hreadyout,
    input hresp,
    input [31:0] hrdata,
    input [1:0] slave_sel,

    output reg [1:0] sel,
    output reg [31:0] haddr,
    output reg hwrite,
    output reg [2:0] hsize,
    output reg [2:0] hburst,
    output reg [1:0] htrans,
    output reg hready,
    output reg [31:0] hwdata,
    output reg [31:0] dout
);

reg [1:0] present_state, next_state;

parameter idle = 2'b00;
parameter setup = 2'b01; // Setup state
parameter transfer = 2'b10; // Transfer state

// State transition
always @(posedge hclk or negedge hresetn) begin
    if (!hresetn)
        present_state <= idle;
    else
        present_state <= next_state;
end

// Output logic and state transitions
always @(*) begin
    // Default assignments
    sel    = 2'b00;
    haddr  = 32'h0000_0000;
    hwrite = 1'b0;
    hsize  = 3'b010; // 32-bit transfers (could be 3'b000 for byte, 3'b001 for half-word, adjust as needed)
    hburst = 3'b000; // Single transfer
    htrans = 2'b00; // IDLE
    hready = 1'b0;
    hwdata = 32'h0000_0000;
    dout   = 32'h0000_0000;

    case (present_state)
        idle: begin
            if (enable) begin
                // Start the transaction
                next_state = setup;
                htrans = 2'b10; // NONSEQ
            end else begin
                next_state = idle;
            end
        end
        setup: begin
            sel    = slave_sel;
            haddr  = addr;
            hwrite = wr;
            htrans = 2'b01; // BUSY
            hready = 1'b1;
            hwdata = data_in;

            if (hreadyout) begin
                // Move to the transfer state
                next_state = transfer;
            end else begin
                next_state = setup;
            end
        end
        transfer: begin
            sel    = slave_sel;
            haddr  = addr;
            hwrite = wr;
            htrans = 2'b00; // IDLE
            hready = 1'b1;

            if (wr) begin
                // Writing data, wait for completion
                hwdata = data_in;
                if (hreadyout) begin
                    next_state = idle;
                end else begin
                    next_state = transfer;
                end
            end else begin
                // Reading data
                dout = hrdata;
                if (hreadyout) begin
                    next_state = idle;
                end else begin
                    next_state = transfer;
                end
            end
        end
        default: begin
            // Default assignments
            sel    = 2'b00;
            haddr  = 32'h0000_0000;
            hwrite = 1'b0;
            hsize  = 3'b010;
            hburst = 3'b000;
            htrans = 2'b00;
            hready = 1'b0;
            hwdata = 32'h0000_0000;
            dout   = 32'h0000_0000;
            next_state = idle;
        end
    endcase
end

endmodule
