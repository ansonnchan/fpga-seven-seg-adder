// maps 4-bit hex digit data[3:0] to seven segments 
// outputs are active low (so 0 = segment on)

// segments[6:0] = {g, f, e, d, c, b, a}.


module sevenseg(input  logic [3:0] data,
                output logic [6:0] segments);

  always_comb
    case (data)
      //                     gfe_dcba
      4'h0:    segments = 7'b100_0000;  // 40
      4'h1:    segments = 7'b111_1001;  // 79 
      4'h2:    segments = 7'b010_0100;  // 24
      4'h3:    segments = 7'b011_0000;  // 30
      4'h4:    segments = 7'b001_1001;  // 19
      4'h5:    segments = 7'b001_0010;  // 12
      4'h6:    segments = 7'b000_0010;  // 02
      4'h7:    segments = 7'b111_1000;  // 78
      4'h8:    segments = 7'b000_0000;  // 00
      4'h9:    segments = 7'b001_1000;  // 18
      4'hA:    segments = 7'b000_1000;  // 08
      4'hB:    segments = 7'b000_0011;  // 03  (b)
      4'hC:    segments = 7'b010_0111;  // 27  (c)
      4'hD:    segments = 7'b010_0001;  // 21  (d)
      4'hE:    segments = 7'b000_0110;  // 06  
      4'hF:    segments = 7'b000_1110;  // 0E
      default: segments = 7'b111_1111;  // all off
    endcase

endmodule
