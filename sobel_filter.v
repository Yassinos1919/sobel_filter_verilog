`timescale 1ns/1ps
module sobel_filter (
    input clk,
    input rst_n,
    input valid_in,
    input [7:0] pixel_in,
    output reg valid_out,
    output reg [7:0] pixel_out
);
    parameter W = 64;

    reg [7:0] l0 [0:W-1];
    reg [7:0] l1 [0:W-1];
    reg [7:0] l2 [0:W-1];
    reg [6:0] x = 0, y = 0;

    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            x <= 0; y <= 0; valid_out <= 0;
            for (i = 0; i < W; i = i + 1) begin
                l0[i] <= 0; l1[i] <= 0; l2[i] <= 0;
            end
        end else if (valid_in) begin
            // Shift des lignes
            for (i = W-1; i > 0; i = i - 1) begin
                l0[i] <= l0[i-1];
                l1[i] <= l1[i-1];
                l2[i] <= l2[i-1];
            end
            l0[0] <= l1[0];
            l1[0] <= l2[0];
            l2[0] <= pixel_in;

            // Compteurs
            if (x == W-1) begin 
                x <= 0; 
                y <= y + 1; 
            end else begin
                x <= x + 1;
            end
        end
    end

    // Fenêtre 3x3 avec padding 0
    wire [7:0] p00 = (y>=1 && x>=1) ? l0[x-1] : 8'd0;
    wire [7:0] p01 = (y>=1) ? l0[x] : 8'd0;
    wire [7:0] p02 = (y>=1 && x<W-1) ? l0[x+1] : 8'd0;
    wire [7:0] p10 = (x>=1) ? l1[x-1] : 8'd0;
    wire [7:0] p11 = l1[x];
    wire [7:0] p12 = (x<W-1) ? l1[x+1] : 8'd0;
    wire [7:0] p20 = (x>=1) ? l2[x-1] : 8'd0;
    wire [7:0] p21 = l2[x];
    wire [7:0] p22 = (x<W-1) ? l2[x+1] : 8'd0;

    // === UNIQUEMENT Gy (contours verticaux) ===
    wire signed [10:0] Gy = p20 + {p21,1'b0} + p22 - (p00 + {p01,1'b0} + p02);  // *2 = <<1
    wire [10:0] absGy = (Gy < 0) ? -Gy : Gy;

    // Sortie : magnitude = |Gy|
    always @(posedge clk) begin
        valid_out <= valid_in && (x >= 1) && (y >= 1);
        pixel_out <= (absGy > 255) ? 8'd255 : absGy[7:0];
    end
endmodule