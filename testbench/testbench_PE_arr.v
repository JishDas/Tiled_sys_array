`timescale 1ns / 1ps

module tb_PE();

    // Q15 Format Constants
    localparam Q15_P_5   = 16'h4000; // 0.5
    localparam Q15_P_25  = 16'h2000; // 0.25
    localparam Q15_P_125 = 16'h1000; // 0.125
    
    // Expected Result: (0.5 * 0.25) + 0.125 = 0.25
    localparam EXP_S_OUT = 16'h2000; 
    // Expected East Output (passes W input)
    localparam EXP_E_OUT = 16'h2000; 

    // --- DUT Inputs ---
    reg clk;
    reg rst;
    reg ap_start;
    reg top;
    reg signed [15:0] n[0:1];
    reg signed [15:0] w[0:1];

    // --- DUT Outputs ---
    wire signed [15:0] regoutE[0:1];
    wire signed [15:0] regoutS[0:1];

    // --- Instantiate the PE ---
    // (Assuming PE.v is in the same directory)
    PE_Arr dut (
        .clk(clk),
        .rst(rst),
        .ap_start(ap_start),

      .ipA_0(n[0]),
      .ipA_1(n[1]),
      .ipB_0(w[0]),
      .ipB_1(w[1]),
      .op_0(regoutS[0]),
      .op_1(regoutS[1])
    );

    // 1. Clock Generator
    always #5 clk = ~clk;

    // 2. Main Test Stimulus
    initial begin
        // --- Initialization ---
        $display("--- PE Testbench Start ---");
        clk = 1'b0;
        rst = 1'b1;
        ap_start = 1'b0;
        top = 1'b0; // Test as a non-top-row PE

        @(posedge clk);
        // rst is latched

        @(negedge clk);
        rst = 1'b0;
        $display("TIME: %0t: Reset released.", $time);
        $display("TIME: %0t: Asserting ap_start. Loading N (A=0.5) and W (B=0.25).", $time);
        ap_start = 1'b1;

        @(posedge clk);     // ldA0
        // ap_start is latched
        
        @(negedge clk);
        ap_start = 1'b0;

        @(posedge clk);     // ldA1
        n[0] = Q15_P_5;
        n[1] = Q15_P_25;

        @(posedge clk);     // ldA2
        n[0] = Q15_P_25;
        n[1] = Q15_P_5;

        @(posedge clk);     // ldA3
        n[0] = Q15_P_125;
        n[1] = Q15_P_25; 

        @(posedge clk);     // ldA4
        n[0] = Q15_P_5;
        n[1] = Q15_P_125;

        @(posedge clk);     // ldB0
        n[0] = Q15_P_125;  // psum
        n[1] = Q15_P_25;
        w[0] = Q15_P_25;
        w[1] = Q15_P_5;
          
        @(posedge clk);
        w[0] = Q15_P_125;
        w[1] = Q15_P_25;

        @(posedge clk);
        w[0] = Q15_P_5;
        w[1] = Q15_P_125;

      $display("TIME: %0t: FSM in ldout. (0.5*0.25)+0.125 is calculated.", $time);
        
        // --- Verification ---
        if (regoutS[0] == EXP_S_OUT && regoutE[0] == EXP_E_OUT) begin
            $display("--- TEST PASSED ---");
            $display("regoutS = %h (Expected: %h)", regoutS[0], EXP_S_OUT);
            $display("regoutE = %h (Expected: %h)", regoutE[0], EXP_E_OUT);
        end else begin
            $display("---!!! TEST FAILED !!!---");
            $display("regoutS = %h (Expected: %h)", regoutS[0], EXP_S_OUT);
            $display("regoutE = %h (Expected: %h)", regoutE[0], EXP_E_OUT);
        end

        #100;
        $finish;
    end

    initial begin
        $dumpfile("pe_test.vcd");
        $dumpvars(0, tb_PE);
    end
endmodule