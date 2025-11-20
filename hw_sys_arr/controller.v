module memController(

    // input control args
    input ap_start,
    output reg ap_done,

    // input sync args
    input clk, 
    input rst,

    // input instrn arg
    input [4:0]instrn,

    // output regs
    output reg st_ldA,
    output reg st_ldB,
    output reg st_acC
);
localparam  idle    = 0;
localparam  ldA     = 1;
localparam  ldB     = 2;
localparam  ldB_acC = 3;
localparam  acC     = 4;

reg [2:0]next_state;
reg [3:0]counter;
reg [2:0]num_ldA = 3'd4;
reg [3:0]num_ldB = 3'd3;
reg [3:0]num_ldB_acC = 3'd2;
reg [2:0]num_acC = 3'd4;

always @(posedge clk) begin

    if(rst) begin
        next_state   <= idle;
        st_ldA  <= 0;
        st_ldB  <= 0;
        st_acC  <= 0;
        counter <= 0;
        ap_done <= 0;
    end

    else if(ap_start) begin
        next_state   <= ldA;
        st_ldA  <= 1;
        counter <= 3'd1;
    end

    else if (instrn == 0) begin
        ap_done <= 1;
    end

    else begin
        case (next_state)
            ldA : begin
                if (counter < num_ldA) begin
                    st_ldA  <= 1;
                    counter <= counter + 1;
                end
                else begin
                    st_ldA <= 0;
                    st_ldB <= 1;
                    counter <= 0;
                    next_state   <= ldB;
                end
            end 

            ldB : begin
                if(counter < num_ldB) begin
                    counter <= counter+1;
                end
                else begin
                    counter      <= 0;
                    next_state   <= ldB_acC;
                    st_acC       <= 1;   
                end
            end

            ldB_acC : begin
                if (counter < num_ldB_acC) begin
                    counter <= counter + 1;
                end
                else begin
                    st_ldB <= 0;
                    counter <= 0;
                    next_state  <= acC;
                end
            end

            acC : begin
                if (counter < num_acC) begin
                    counter <= counter + 1;
                end
                else begin
                    st_acC <= 0;
                    counter <= 0;
                    next_state  <= idle;
                    ap_done <= 1;
                end
            end
            
            default: begin
                next_state <= idle;
                ap_done    <= 0;
            end
        endcase
    end
    
end


endmodule