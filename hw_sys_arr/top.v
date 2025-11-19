module top_sysArr(

    input clk,rst,

    input [4:0]instrn,

    input g_ap_start,
    output reg g_ap_done
);
reg l_ap_done;
wire l_ap_start;
reg [2:0]k_factor;
reg next_state;
reg [2:0]offsetA, offsetB;
reg [3:0]counter;

    sysArr_4_4 dut(
        .clk(clk), .rst(rst), .ap_start(l_ap_start), .ap_done(l_ap_done), .k_factor(k_factor), .offsetA(offsetA), .offsetB(offsetB), .instrn(instrn)
    );

    assign k_factor = instrn >> 2; // instrn/4
    assign l_ap_start = g_ap_start;

    always@(posedge clk) begin
        
        if(instrn == 0) begin
            g_ap_done <= 1;
        end

        else if(rst) begin
            next_state  <= 0;
            offsetA     <= 0;
            offsetB     <= 0;
            counter     <= 0;
        end

        if(g_ap_start) begin
            next_state  <= 1;
        end

        else if(next_state == 1) begin
                if(counter <  k_factor*k_factor) begin
                    g_ap_done   <= 0;
                    if(l_ap_done == 1) begin
                        offsetB     <= offsetB+1;
                        if(offsetB == k_factor) begin
                            offsetA <= offsetA+1;
                            offsetB <= 0;
                        end
                        counter <= counter+1;
                    end 
                end
                else begin
                    g_ap_done   <= 1;
                    next_state  <= 0;
                end
        end
    end
endmodule