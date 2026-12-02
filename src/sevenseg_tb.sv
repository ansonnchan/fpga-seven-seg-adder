// Self-checking testbench for sevenseg.
// Reads sevenseg.tv (hex, outputs first: segments_data).

module testbench();
  logic        clk, reset;

  // Declared in the order the lab wants them shown in the waveform
  logic [3:0]  data;
  logic [6:0]  segments, segments_expected;

  logic [31:0] vectornum, errors;
  logic [11:0] testvectors[10000:0];   // 8-bit segments field + 4-bit data

  // Device under test
  sevenseg dut(.data(data), .segments(segments));

  // Clock with a period of 10 time units
  always begin
    clk = 1; #5;
    clk = 0; #5;
  end

  // Load vectors and pulse reset
  initial begin
    $readmemh("sevenseg.tv", testvectors);
    vectornum = 0;
    errors    = 0;
    reset = 1; #22;
    reset = 0;
  end

  // Apply the next vector shortly after the rising edge
  always @(posedge clk) begin
    #1;
    {segments_expected, data} = testvectors[vectornum][10:0];
  end

  // Check the result on the falling edge
  always @(negedge clk)
    if (~reset) begin
      if (segments !== segments_expected) begin
        $display("Error: data = %h", data);
        $display("  segments = %h (%h expected)", segments, segments_expected);
        errors = errors + 1;
      end
      vectornum = vectornum + 1;
      if (testvectors[vectornum] === 12'bx) begin
        $display("%d tests completed with %d errors", vectornum, errors);
        $stop;
      end
    end
endmodule
