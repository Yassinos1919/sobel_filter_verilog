`timescale 1ns/1ps
module tb_sobel_python;
    reg clk = 0;
    reg rst_n = 0;
    reg [7:0] pixel_in;
    reg valid_in;
    wire [7:0] pixel_out;
    wire valid_out;

    // Instanciation du module modifié : détection uniquement des contours verticaux (Gy)
    sobel_filter dut (.*);

    // Horloge 100 MHz (période 10 ns)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sobel.vcd");
        $dumpvars(0, tb_sobel_python);
        #20 rst_n = 1;  // Sortie du reset après 20 ns
    end

    // === Lecture des pixels depuis pixels.txt (fiable sous Windows) ===
    integer fd;
    initial fd = $fopen("pixels.txt", "r");

    always @(posedge clk) begin
        if (fd == 0) begin
            valid_in <= 0;
        end else if (!$feof(fd)) begin
            if ($fscanf(fd, "%d\n", pixel_in) == 1)
                valid_in <= 1;
            else
                valid_in <= 0;
        end else begin
            valid_in <= 0;
            #200 $finish;  // Fin de simulation propre
        end
    end

    // === Envoi des pixels filtrés vers Python via stdout ===
    // Le DUT ne sort que |Gy| → contours verticaux uniquement
    always @(posedge clk) begin
        if (valid_out)
            $display("%d", pixel_out);
    end

endmodule