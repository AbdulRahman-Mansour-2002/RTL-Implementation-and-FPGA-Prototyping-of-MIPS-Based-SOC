import stim_pkg::*;
import shared_pkg::*;

module MIPS_tb ();
    instr_gen gen;
    int fd;
    bit [(WIDTH-1):0] instr_temp;

    logic clk, rstn;
    logic [31:0] test_value, EPC;

    MIPS DUT (.clk(clk), .rst(rstn), .WE(1'b0), .W_Data(0), .EPC(EPC), .test_value(test_value));

    always 
        #1 clk = ~clk;

    always @(posedge clk)
        gen.cvGrp.sample();

    initial begin
        clk = 1;    rstn = 0;
        gen = new();

        // Creating the instructions file
        fd = $fopen("instructions.txt", "w");
        assert(fd);
        repeat ((I_MEM_W/4)) begin
            assert(gen.randomize());
            $fdisplay(fd, "// %0s", gen.instr_s);
            for (int i = 0; i < 4; i++) begin
                case (i)
                    0:  instr_temp = gen.instr[7:0];
                    1:  instr_temp = gen.instr[15:8];
                    2:  instr_temp = gen.instr[23:16];
                    3:  instr_temp = gen.instr[31:24];
                endcase
                $fdisplay(fd, "%2h", instr_temp); 
                if (i == 3)
                    $fdisplay(fd, "\n");
            end
        end
        $fclose(fd);

        // Memory contents
        $readmemh("instructions.txt", DUT.IF.inst_mm.I_MEM, 0, (I_MEM_W - 1));
        $readmemh("mem_content.txt",  DUT.IM.DATA_MEMORY_ut.D_MEM, 0, (1024*28 - 1));

        @(negedge clk) rstn = 1;
        
        for (int i = 0; i < 15000; i++) begin
            gen.opcode = opcode_e'(DUT.IF.inst_mm.RD[31:26]);
            gen.funct  = functR_e'(DUT.IF.inst_mm.RD[5:0]);
            // $display("i = %0d, PC = %0d", i, (DUT.PC/4));
            @(negedge clk) 
            if ((DUT.PC_PlsM - 4) == 4*N_INSTR)
                break;
        end
        $stop;
    end    
endmodule