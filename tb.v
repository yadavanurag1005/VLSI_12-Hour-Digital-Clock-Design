`timescale 1ns/1ps

module tb_count_clock;

  // TB signals
  reg clk;
  reg reset;
  reg ena;
  wire pm;
  wire [7:0] hh;
  wire [7:0] mm;
  wire [7:0] ss;

  // Decimal converted wires (for $monitor)
  wire [7:0] hh_dec, mm_dec, ss_dec;

  // Convert BCD to decimal
  assign hh_dec = hh[7:4]*10 + hh[3:0];
  assign mm_dec = mm[7:4]*10 + mm[3:0];
  assign ss_dec = ss[7:4]*10 + ss[3:0];

  // Instantiate DUT (make sure this module is in design.sv)
  count_clock uut (
    .clk(clk),
    .reset(reset),
    .ena(ena),
    .pm(pm),
    .hh(hh),
    .mm(mm),
    .ss(ss)
  );

  // Fast clock for quick simulation
  initial begin
    clk = 0;
    forever #1 clk = ~clk; // 2 ns period (fast for sim)
  end

  // Stimulus
  initial begin
    reset = 1;
    ena   = 0;
    #10;
    reset = 0;
    ena   = 1;

    // run simulation for a while to observe behavior
    #2000;
    $display("Asserting reset");
    reset = 1;
    #4;
    reset = 0;
    #500;
    $finish;
  end

  // VCD dump for GTKWave / EDA Playground
  initial begin
    $dumpfile("count_clock.vcd");
    $dumpvars(0, tb_count_clock);
  end

  // Monitor output
  initial begin
    $display("Time(ns) | PM | HH:MM:SS");
    $monitor("%0t |  %b | %02d:%02d:%02d", $time, pm, hh_dec, mm_dec, ss_dec);
  end

endmodule