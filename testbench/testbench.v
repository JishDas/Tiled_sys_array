`timescale 1ns / 1ps

module tb_sysArr;

    // Inputs
    reg ap_start;
    reg [4:0] instrn;
    reg clk;
    reg rst;

    // Outputs
    wire ap_done;

    // Loop variables
    integer k, j;

    // Instantiate the Unit Under Test (UUT)
    top_sysArr dut (
        .g_ap_start(ap_start), 
        .instrn(instrn), 
        .clk(clk), 
        .rstG(rst), 
        .g_ap_done(ap_done)
    );

    always #5 clk = !clk;

    initial begin
        $dumpfile("final.vcd");
        $dumpvars(0, tb_sysArr);
    end

    initial begin
        // --- Initialization ---
        $display("--- Testbench Started ---");

         // --- Load Memories ---
        // Using hierarchical path to access the DUT's internal memory
        $display("TIME: %0t: Loading mem_a.hex into DUT memA...", $time);
        $readmemh("../golden_ref/mem_a.hex", dut.dut.memA);

        $display("TIME: %0t: Loading mem_b.hex into DUT memB...", $time);
        $readmemh("../golden_ref/mem_b.hex", dut.dut.memB);

        #10;
        $display("--- VERIFICATION: Printing first 4 elements of memA ---");
        for (k = 0; k < 64; k = k + 1) begin
            $display("memA[%0d] = Hex: %h | Dec: %d", k, dut.dut.memA[k], dut.dut.memA[k]);
        end
        $display("--- VERIFICATION: Printing first 4 elements of memB ---");
        for (k = 0; k < 64; k = k + 1) begin
            $display("memB[%0d] = Hex: %h | Dec: %d", k, dut.dut.memB[k], dut.dut.memB[k]);
        end
        $display("-------------------------------------------------------");
    end

    initial begin

        // Reset operation
        clk = 1'b0;
        rst = 1'b1;
        ap_start = 1'b0;
        instrn = 5'd4; 
        
        // --- Apply Reset ---
        @(negedge clk);
        rst = 1'b0;
        $display("TIME: %0t: Reset released.", $time);

        // --- Start the Computation ---
        $display("TIME: %0t: Asserting ap_start.", $time);
        ap_start = 1'b1;
        @(negedge clk);
        ap_start = 1'b0;

        // --- Wait for Completion ---
        $display("TIME: %0t: Computation started. Waiting for ap_done...", $time);
        wait (ap_done == 1);
        $display("TIME: %0t: ap_done received. Computation finished.", $time);

        #10;
        $display("--- VERIFICATION: Printing first 4 elements of memC ---");
        for (k = 0; k < 255; k = k + 1) begin
            // %h prints hex, %d prints decimal. 
            // We use hierarchical access: tb_top_sysArr.dut.memA
            $display("memC[%0d] = Hex: %h", k, dut.dut.memC[k]);
        end
        $display("-------------------------------------------------------");

        #100; 

        // --- Dump Output Memory ---
        $display("TIME: %0t: Writing DUT memC to mem_c_out.hex...", $time);
        $writememh("memC.hex", dut.dut.memC);


        $display("--- Simulation Finished ---");
        $finish;
    end

endmodule