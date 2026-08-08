`timescale 1ns/1ps

module fft_tb;
  real inp_real[0:7];
  real inp_imag[0:7];
  real out_real[0:7];
  real out_imag[0:7];
  real r, i;
  integer k;

  // Scalar real variables for VCD dumping (Icarus Verilog does not dump unpacked arrays)
  real inp_r0, inp_r1, inp_r2, inp_r3, inp_r4, inp_r5, inp_r6, inp_r7;
  real out_r0, out_r1, out_r2, out_r3, out_r4, out_r5, out_r6, out_r7;
  real out_i0, out_i1, out_i2, out_i3, out_i4, out_i5, out_i6, out_i7;

  // Assign array values to scalar variables continuously
  always @(*) begin
    inp_r0 = inp_real[0]; inp_r1 = inp_real[1]; inp_r2 = inp_real[2]; inp_r3 = inp_real[3];
    inp_r4 = inp_real[4]; inp_r5 = inp_real[5]; inp_r6 = inp_real[6]; inp_r7 = inp_real[7];

    out_r0 = out_real[0]; out_r1 = out_real[1]; out_r2 = out_real[2]; out_r3 = out_real[3];
    out_r4 = out_real[4]; out_r5 = out_real[5]; out_r6 = out_real[6]; out_r7 = out_real[7];

    out_i0 = out_imag[0]; out_i1 = out_imag[1]; out_i2 = out_imag[2]; out_i3 = out_imag[3];
    out_i4 = out_imag[4]; out_i5 = out_imag[5]; out_i6 = out_imag[6]; out_i7 = out_imag[7];
  end
  
  fft_8 DUT(
    .inp_real(inp_real),
    .inp_imag(inp_imag),
    .out_real(out_real),
    .out_imag(out_imag),
    .r(r),
    .i(i)
  );
  
  task print_results(input string test_name);
    begin
      $display("========================================");
      $display("TEST: %s", test_name);
      $display("========================================");
      $display("INPUT REAL:  [%0f, %0f, %0f, %0f, %0f, %0f, %0f, %0f]", 
               inp_real[0], inp_real[1], inp_real[2], inp_real[3], inp_real[4], inp_real[5], inp_real[6], inp_real[7]);
      $display("OUTPUT REAL: [%0f, %0f, %0f, %0f, %0f, %0f, %0f, %0f]", 
               out_real[0], out_real[1], out_real[2], out_real[3], out_real[4], out_real[5], out_real[6], out_real[7]);
      $display("OUTPUT IMAG: [%0f, %0f, %0f, %0f, %0f, %0f, %0f, %0f]", 
               out_imag[0], out_imag[1], out_imag[2], out_imag[3], out_imag[4], out_imag[5], out_imag[6], out_imag[7]);
      $display("----------------------------------------\n");
    end
  endtask

  initial begin
    // Clear imag inputs
    for (k = 0; k < 8; k = k + 1) inp_imag[k] = 0.0;

    // Test Case 1: Ramp Input [1..8]
    inp_real[0] = 1.0; inp_real[1] = 2.0; inp_real[2] = 3.0; inp_real[3] = 4.0;
    inp_real[4] = 5.0; inp_real[5] = 6.0; inp_real[6] = 7.0; inp_real[7] = 8.0;
    #10;
    print_results("Ramp Input [1..8]");

    // Test Case 2: Constant DC Input [2..2]
    for (k = 0; k < 8; k = k + 1) inp_real[k] = 2.0;
    #10;
    print_results("Constant DC Input [2..2]");

    // Test Case 3: Impulse Input [8, 0, 0, 0, 0, 0, 0, 0]
    inp_real[0] = 8.0;
    for (k = 1; k < 8; k = k + 1) inp_real[k] = 0.0;
    #10;
    print_results("Impulse Input [8, 0, ...]");

    // Test Case 4: Alternating Signal [4, -4, 4, -4, 4, -4, 4, -4]
    for (k = 0; k < 8; k = k + 1) inp_real[k] = (k % 2 == 0) ? 4.0 : -4.0;
    #10;
    print_results("Alternating Signal [4, -4, 4, -4...]");

    // Test Case 5: Cosine Wave Input
    inp_real[0] = 1.0;  inp_real[1] = 0.707; inp_real[2] = 0.0;   inp_real[3] = -0.707;
    inp_real[4] = -1.0; inp_real[5] = -0.707; inp_real[6] = 0.0;  inp_real[7] = 0.707;
    #10;
    print_results("Cosine Wave Input");

    #10;
    $finish;
  end
  
  initial begin
    $dumpfile("fft.vcd");
    $dumpvars(0, fft_tb);
  end
endmodule
