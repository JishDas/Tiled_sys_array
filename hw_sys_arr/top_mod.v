module top_sysArr (

    // input sig
    input ap_start,

    // input instrn
    input [4:0]instrn,

    // glbl
    input clk, rst,

    output ap_done

);

reg signed [15:0]memA[0:15];    // mem_bufA
reg [3:0]nxtLineA;      // next line to ld from A
reg signed [15:0]memB[0:15];    // mem_bufB
reg signed [15:0]memC[0:15];    // mum_bufC
reg signed [63:0]ip_vecA;
reg signed [63:0]ip_vecB;
reg signed [63:0]op_vec;
wire st_ldA, st_ldB, st_acC;
reg [2:0]counterB, counterC;

PE_Arr pe_arr (.ipA(ip_vecA), .ipB(ip_vecB), .op(op_vec), .rst(rst), .clk(clk), .ap_start(ap_start)); 
memController control(.ap_start(ap_start), .ap_done(ap_done), .clk(clk), .rst(rst), .instrn(instrn), .st_ldA(st_ldA), .st_ldB(st_ldB), .st_acC(st_acC));

always @(posedge clk) begin

    if(rst) begin
        nxtLineA    <= 2'd3;
        ip_vecA     <= 0;
        ip_vecB     <= 0;
        counterB     <= 3'd0;
        counterC    <= 3'd7;
    end

    if(st_ldA) begin
        ip_vecA[15:0]  <= memA[nxtLineA];
        ip_vecA[31:16] <= memA[nxtLineA+4];
        ip_vecA[47:32] <= memA[nxtLineA+8];
        ip_vecA[63:48] <= memA[nxtLineA+12];
        
        nxtLineA       <= nxtLineA-1;
    end

    if(st_ldB) begin
        case(counterB)
            3'd0 : begin
                ip_vecB[15:0]   <= memB[0];
                ip_vecB[31:16]  <= 0;
                ip_vecB[47:32]  <= 0;
                ip_vecB[63:48]  <= 0;
            end

            3'd1 : begin
                ip_vecB[15:0]   <= memB[1];
                ip_vecB[31:16]  <= memB[4];
                ip_vecB[47:32]  <= 0;
                ip_vecB[63:48]  <= 0;
            end

            3'd2 : begin
                ip_vecB[15:0]   <= memB[2];
                ip_vecB[31:16]  <= memB[5];
                ip_vecB[47:32]  <= memB[8];
                ip_vecB[63:48]  <= 0;
            end

            3'd3 : begin
                ip_vecB[15:0]   <= memB[3];
                ip_vecB[31:16]  <= memB[6];
                ip_vecB[47:32]  <= memB[9];
                ip_vecB[63:48]  <= memB[12];
            end

            3'd4 : begin
                ip_vecB[15:0]   <= 0;
                ip_vecB[31:16]  <= memB[7];
                ip_vecB[47:32]  <= memB[10];
                ip_vecB[63:48]  <= memB[13];
            end

            3'd5 : begin
                ip_vecB[15:0]   <= 0;
                ip_vecB[31:16]  <= 0;
                ip_vecB[47:32]  <= memB[11];
                ip_vecB[63:48]  <= memB[14];
            end

            3'd6 : begin
                ip_vecB[15:0]   <= 0;
                ip_vecB[31:16]  <= 0;
                ip_vecB[47:32]  <= 0;
                ip_vecB[63:48]  <= memB[15];
            end
        endcase
        counterB <= counterB+1;
    end

    if(st_acC) begin

        case(counterC)
            3'd6 : begin
                memC[0]     <= op_vec[15:0];
            end

            3'd5 : begin
                memC[1]     <= op_vec[15:0];
                memC[4]     <= op_vec[31:16];
            end

            3'd4 : begin
                memC[2]     <= op_vec[15:0];
                memC[5]     <= op_vec[31:16];
                memC[8]     <= op_vec[47:32];
            end

            3'd3 : begin
                memC[3]     <= op_vec[15:0];
                memC[6]     <= op_vec[31:16];
                memC[9]     <= op_vec[47:32];
                memC[12]    <= op_vec[63:48];
            end

            3'd2 : begin
                memC[7]     <= op_vec[31:16];
                memC[10]    <= op_vec[47:32];
                memC[13]    <= op_vec[63:48];
            end

            3'd1 : begin
                memC[11]    <= op_vec[47:32];
                memC[14]    <= op_vec[63:48];
            end

            3'd0 : begin
                memC[15]    <= op_vec[63:48];
            end

        endcase
        counterC = counterC-1;
    end
    
end
    
endmodule