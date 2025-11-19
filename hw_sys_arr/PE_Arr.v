module PE_Arr(

    // input controls
    input clk, 
    input rst,
    input ap_start,

    // input data -> flattened
    input signed [63:0] ipA,
    input signed [63:0] ipB,

    // output data
    output signed [63:0] op
);
// wire interconnection mesh
wire [15:0] hw [0:15];  
wire [15:0] vw [0:11];

// PE arr

// ROW 0
PE pe_dut_00 (.n(ipA[15:0]),  .regoutS(vw[0]), .regoutE(hw[0]), .w(ipB[15:0]),  .top(1'b1), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_01 (.n(ipA[31:16]), .regoutS(vw[1]), .regoutE(hw[1]), .w(hw[0]),      .top(1'b1), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_02 (.n(ipA[47:32]), .regoutS(vw[2]), .regoutE(hw[2]), .w(hw[1]),      .top(1'b1), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_03 (.n(ipA[63:48]), .regoutS(vw[3]), .regoutE(hw[3]), .w(hw[2]),      .top(1'b1), .ap_start(ap_start), .clk(clk), .rst(rst));

// ROW 1
PE pe_dut_10 (.n(vw[0]), .regoutS(vw[4]), .regoutE(hw[4]), .w(ipB[31:16]), .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_11 (.n(vw[1]), .regoutS(vw[5]), .regoutE(hw[5]), .w(hw[4]),      .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_12 (.n(vw[2]), .regoutS(vw[6]), .regoutE(hw[6]), .w(hw[5]),      .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_13 (.n(vw[3]), .regoutS(vw[7]), .regoutE(hw[7]), .w(hw[6]),      .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));

// ROW 2
PE pe_dut_20 (.n(vw[4]), .regoutS(vw[8]),  .regoutE(hw[8]),  .w(ipB[47:32]), .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_21 (.n(vw[5]), .regoutS(vw[9]),  .regoutE(hw[9]),  .w(hw[8]),      .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_22 (.n(vw[6]), .regoutS(vw[10]), .regoutE(hw[10]), .w(hw[9]),      .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_23 (.n(vw[7]), .regoutS(vw[11]), .regoutE(hw[11]), .w(hw[10]),     .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));

// ROW 3
PE pe_dut_30 (.n(vw[8]),  .regoutS(op[15:0]),  .regoutE(hw[12]), .w(ipB[63:48]), .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_31 (.n(vw[9]),  .regoutS(op[31:16]), .regoutE(hw[13]), .w(hw[12]),     .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_32 (.n(vw[10]), .regoutS(op[47:32]), .regoutE(hw[14]), .w(hw[13]),     .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));
PE pe_dut_33 (.n(vw[11]), .regoutS(op[63:48]), .regoutE(hw[15]), .w(hw[14]),     .top(1'b0), .ap_start(ap_start), .clk(clk), .rst(rst));

endmodule