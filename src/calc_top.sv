// Adding calculator
// Two 4-bit registers A and B are loaded from SW[3:0] on the KEY[1] clock;
// their 5-bit sum is shown on {HEX1, HEX0}.

module calc_top(input  logic [9:0] SW,
                input  logic [1:0] KEY,
                output logic [9:0] LEDR,
                output logic [6:0] HEX5,
                output logic [6:0] HEX4,
                output logic [6:0] HEX3,
                output logic [6:0] HEX2,
                output logic [6:0] HEX1,
                output logic [6:0] HEX0);


  logic       clk, reset_n;
  logic [3:0] A, B;
  logic [4:0] sum;

  assign clk     = KEY[1];   // rising edge when the button is released
  assign reset_n = KEY[0];   // synchronous, active low

  // Register A - enabled by SW[9]
  always_ff @(posedge clk)
    if (~reset_n)   A <= 4'b0;
    else if (SW[9]) A <= SW[3:0];

  // Register B - enabled by SW[8]
  always_ff @(posedge clk)
    if (~reset_n)   B <= 4'b0;
    else if (SW[8]) B <= SW[3:0];

  // 5-bit sum so the carry is kept 
  // max sum is F + F = 1E 
  assign sum = A + B;

  // Displays
  sevenseg dispA (.data(A),                .segments(HEX5));
  sevenseg dispB (.data(B),                .segments(HEX3));
  sevenseg dispS1(.data({3'b000, sum[4]}), .segments(HEX1));
  sevenseg dispS0(.data(sum[3:0]),         .segments(HEX0));

  assign HEX4 = 7'b111_1111;   // off (active low)
  assign HEX2 = 7'b111_1111;   // off 

  assign LEDR = SW;

endmodule
