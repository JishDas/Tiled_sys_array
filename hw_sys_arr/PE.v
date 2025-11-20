module PE(
    // input wires
    input signed [15:0]n,
    input signed [15:0]w,

    // output regs
    output reg signed [15:0]regoutE,
    output reg signed [15:0]regoutS,

    // clk, rst
    input clk, 
    input rst,

    // top PE (partial sum - no need)?
    input top,

    // start, end
    input ap_start
);
wire [15:0]ipdmux_to_muxout, ipdmux_to_reginN, ipdmux_to_muxadd;
wire [15:0]add_to_muxout, muxout_to_regoutS;
wire [15:0]mux_to_add, mult_to_add;

// ctrl sig
reg [1:0]ctrl_to_dmA;
reg ctrl_to_madd, ctrl_to_mS;

reg [15:0]reginN;
// reg [15:0]latched_w;
reg [2:0]next_state;
reg [1:0]counter;

// for the PE next_state FSM
localparam  idle    = 0;
localparam  ldA_e   = 3;
localparam  ldB     = 5;
localparam  ldpSum  = 4;
localparam  ldout   = 6;
localparam  ldA_s_0 = 1;
localparam  ldA_s_1 = 2;


demux dmuxA (.ip(n), .ctrl(ctrl_to_dmA), .op1(ipdmux_to_muxout), .op2(ipdmux_to_reginN), .op3(ipdmux_to_muxadd));
mux muxS (.ip1(ipdmux_to_muxout), .ip2(add_to_muxout), .ctrl(ctrl_to_mS), .out(muxout_to_regoutS));
mux muxAdd (.ip1(ipdmux_to_muxadd), .ip2(16'd0), .ctrl(ctrl_to_madd), .out(mux_to_add));
adder add_dut (.a(mux_to_add), .b(mult_to_add), .sum(add_to_muxout));
multiplier mult_dut (.a(reginN), .b(w), .prod(mult_to_add));


// For the PE reg ld fsm
always @(posedge clk) begin
    if(rst) begin
        next_state    <= idle;
        reginN  <= 0;
        regoutE <= 0;
        regoutS <= 0;
        counter <= 2'd3;
    end
    else begin
        // latched_w <= w;
        case (next_state)
            idle : begin
                if(ap_start) begin
                    ctrl_to_dmA <= 0;
                    ctrl_to_mS  <= 0;
                    next_state  <= ldA_s_0;
                end
                else begin
                    next_state  <= idle;
                end 
            end
            ldA_s_0 : begin
                    // stall 1 cycle so that the mem sees st_ldA and delivers the data
                    next_state  <= ldA_s_1;
            end

            ldA_s_1 : begin
                if(counter) begin
                    if(counter == 1) begin
                        ctrl_to_dmA = 2'd1;
                    end
                    counter     <= counter - 1;
                    regoutS     <= muxout_to_regoutS;
                end

                else begin
                    reginN      <= ipdmux_to_reginN;
                    next_state  <= ldout;
                    ctrl_to_dmA  <= 2'd2;
                    ctrl_to_mS      <= 1;
                    if(top) begin
                        ctrl_to_madd <= 1;
                    end 
                    else begin
                        ctrl_to_madd <= 0;
                    end
                end
            end

            ldout : begin
                regoutE         <= w;
                regoutS         <= muxout_to_regoutS;
            end

            default: begin
                next_state      <= idle;
            end 
        endcase
    end
    
end

endmodule

module mux(
    input [15:0]ip1,
    input [15:0]ip2,

    input ctrl,

    output [15:0]out
);

assign out = (ctrl == 1'b0) ? (ip1) : ((ctrl == 1'b1) ? ip2 : 1'bx);

endmodule

module demux(
    input [15:0]ip,
    input [1:0]ctrl,

    output [15:0]op1,
    output [15:0]op2,
    output [15:0]op3
);

assign op1 = (ctrl == 2'd0) ? ip : 15'hxxxx;
assign op2 = (ctrl == 2'd1) ? ip : 15'hxxxx;
assign op3 = (ctrl == 2'd2) ? ip : 15'hxxxx;

endmodule

module adder(
    input signed [15:0]a,
    input signed  [15:0]b,
    output reg signed [15:0]sum
);

    localparam signed [15:0] MAX_POS = 16'h7FFF; // +32767
    localparam signed [15:0] MAX_NEG = 16'h8000; // -32768

    // 1. Perform addition with an extra bit to capture overflow
    wire signed [16:0] raw_sum;
    assign raw_sum = {a[15], a} + {b[15], b}; // Sign-extend inputs to 17 bits

    always @(*) begin
        // 2. Check for Overflow/Underflow
        
        // Case: Positive Overflow
        // If we add two positive numbers and get a result > MAX_POS
        // (Signed 17-bit result is positive, but bit 16 is 0 and bit 15 is 1?)
        // Actually simplest check: 
        // If a,b same sign, and result sign differs -> Overflow.
        
        if (a[15] == 0 && b[15] == 0 && raw_sum[15] == 1) begin
            sum = MAX_POS;
        end
        // Case: Negative Overflow (Underflow)
        else if (a[15] == 1 && b[15] == 1 && raw_sum[15] == 0) begin
            sum = MAX_NEG;
        end
        // Normal Case
        else begin
            sum = raw_sum[15:0];
        end
    end

endmodule

module multiplier
(
    input signed [15:0]a,
    input signed [15:0]b,
    output reg signed [15:0]prod
);

localparam signed [15:0] MAX_POS = 16'h7FFF; //  32767
localparam signed [15:0] MAX_NEG = 16'h8000; // -32768
localparam F_BITS = 15;

wire signed [31:0]  raw_product;
assign raw_product = a * b; // Q30 format
wire [31 - (F_BITS + 15) : 0] check_bits;
assign check_bits = raw_product[31 : F_BITS + 15];

always @(*) begin
       if (check_bits == 2'd0) begin
            // Case A: No Overflow (Positive/Zero)
            prod = {raw_product[31], raw_product[29:15]};
        end
        else if (&check_bits) begin // & is reduction AND (checks if all are 1)
            // Case B: No Overflow (Negative)
            prod = {raw_product[31], raw_product[29:15]};
        end
        else begin
            // Case C: Overflow Detected!
            // Look at the ACTUAL sign bit (bit 31) to decide direction.
            if (raw_product[31] == 1'b0) begin
                prod = MAX_POS; // Positive overflow -> Clamp to Max Positive
            end 
            else begin
                prod = MAX_NEG; // Negative overflow -> Clamp to Max Negative
            end
        end
end
endmodule