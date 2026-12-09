`default_nettype none

module tt_um_farid_adder_subtractor (
    input  wire [7:0] ui_in,    // Bus data 8-bit (Operand A atau Operand B)
    output wire [7:0] uo_out,   // Hasil operasi 8-bit (result)
    input  wire [7:0] uio_in,   // Kontrol: [0]=load_a, [1]=load_b, [2]=sub
    output wire [7:0] uio_out,  // Flag: [6]=cout, [7]=overflow
    output wire [7:0] uio_oe,   // Arah pin uio (1=output, 0=input)
    input  wire       ena,      // Aktif tinggi saat desain menyala
    input  wire       clk,      // Clock
    input  wire       rst_n     // Reset aktif rendah
);

    reg  [7:0] reg_a;
    reg  [7:0] reg_b;
    wire       sub;
    wire [7:0] b_modified;
    wire [7:0] result;
    wire       cout;
    wire       overflow;

    assign sub = uio_in[2];

    // Simpan operand A dan B ke register pada rising edge clock
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            reg_a <= 8'd0;
            reg_b <= 8'd0;
        end else if (ena) begin
            if (uio_in[0]) reg_a <= ui_in;
            if (uio_in[1]) reg_b <= ui_in;
        end
    end

    // Logika 8-bit Adder-Subtractor (Two's Complement)
    assign b_modified     = reg_b ^ {8{sub}};
    assign {cout, result} = reg_a + b_modified + sub;
    assign overflow       = (reg_a[7] == b_modified[7]) && (result[7] != reg_a[7]);

    // Pemetaan output chip
    assign uo_out  = result;
    assign uio_out = {overflow, cout, 6'b000000};
    assign uio_oe  = 8'b11000000; // uio[7:6] sebagai output, uio[5:0] sebagai input

    wire _unused = &{uio_in[7:3], 1'b0};

endmodule
