`default_nettype none

// Top-level wrapper standar Tiny Tapeout untuk chip.peruri.co.id
module tt_um_farid_adder_subtractor (
    input  wire [7:0] ui_in,    // Bus input 8-bit untuk operand a dan b
    output wire [7:0] uo_out,   // Output hasil s[7:0]
    input  wire [7:0] uio_in,   // Kontrol: [0]=load_a, [1]=load_b, [2]=m
    output wire [7:0] uio_out,  // Flag output: [6]=cout, [7]=overflow
    output wire [7:0] uio_oe,   // Arah pin uio (1=output, 0=input)
    input  wire       ena,      // Enable desain
    input  wire       clk,      // Clock
    input  wire       rst_n     // Reset aktif rendah
);

    reg  [7:0] a;
    reg  [7:0] b;
    wire       m;
    wire [7:0] s;
    wire       cout;
    wire       overflow;

    assign m = uio_in[2];

    // Memuat operand a dan b dari pin ui_in
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a <= 8'd0;
            b <= 8'd0;
        end else if (ena) begin
            if (uio_in[0]) a <= ui_in;
            if (uio_in[1]) b <= ui_in;
        end
    end

    // Instansiasi rangkaian 8-bit Adder-Subtractor struktural
    adder_subtractor_8bit uut (
        .a        (a),
        .b        (b),
        .m        (m),
        .s        (s),
        .cout     (cout),
        .overflow (overflow)
    );

    assign uo_out  = s;
    assign uio_out = {overflow, cout, 6'b000000};
    assign uio_oe  = 8'b11000000;

    wire _unused = &{uio_in[7:3], 1'b0};

endmodule

// Rangkaian 8-bit Adder-Subtractor (metode 2's complement)
module adder_subtractor_8bit (
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       m,        // 0 = tambah, 1 = kurang
    output wire [7:0] s,
    output wire       cout,
    output wire       overflow
);
    wire [7:0] bx;
    wire [7:1] c;

    // Inversi bit b saat mode pengurangan (m = 1)
    assign bx = b ^ {8{m}};

    full_adder fa0 (.x(a[0]), .y(bx[0]), .cin(m),    .sum(s[0]), .cout(c[1]));
    full_adder fa1 (.x(a[1]), .y(bx[1]), .cin(c[1]), .sum(s[1]), .cout(c[2]));
    full_adder fa2 (.x(a[2]), .y(bx[2]), .cin(c[2]), .sum(s[2]), .cout(c[3]));
    full_adder fa3 (.x(a[3]), .y(bx[3]), .cin(c[3]), .sum(s[3]), .cout(c[4]));
    full_adder fa4 (.x(a[4]), .y(bx[4]), .cin(c[4]), .sum(s[4]), .cout(c[5]));
    full_adder fa5 (.x(a[5]), .y(bx[5]), .cin(c[5]), .sum(s[5]), .cout(c[6]));
    full_adder fa6 (.x(a[6]), .y(bx[6]), .cin(c[6]), .sum(s[6]), .cout(c[7]));
    full_adder fa7 (.x(a[7]), .y(bx[7]), .cin(c[7]), .sum(s[7]), .cout(cout));

    assign overflow = cout ^ c[7];
endmodule

// Modul 1-bit Full Adder
module full_adder (
    input  wire x,
    input  wire y,
    input  wire cin,
    output wire sum,
    output wire cout
);
    assign sum  = x ^ y ^ cin;
    assign cout = (x & y) | (y & cin) | (x & cin);
endmodule
