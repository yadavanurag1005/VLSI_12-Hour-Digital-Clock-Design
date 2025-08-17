`timescale 1ns/1ps

module count_clock
(
  input        clk,
  input        reset,   // synchronous active-high reset
  input        ena,
  output reg   pm,
  output reg [7:0] hh,
  output reg [7:0] mm,
  output reg [7:0] ss
);

  always @(posedge clk) begin
    if (reset) begin
      // Reset values (12:00:00 AM)
      pm <= 1'b0;
      hh <= 8'h12;
      mm <= 8'h00;
      ss <= 8'h00;
    end
    else begin
      if (ena) begin
        // Seconds (BCD: ss[7:4]=tens, ss[3:0]=units)
        if (ss < 8'h59) begin
          if (ss[3:0] < 4'h9) begin
            ss[3:0] <= ss[3:0] + 1'b1;
          end
          else begin
            ss[3:0] <= 4'h0;
            ss[7:4] <= ss[7:4] + 1'b1;
          end
        end
        // Second roll-over
        else begin
          ss <= 8'h00;
          // Minutes
          if (mm < 8'h59) begin
            if (mm[3:0] < 4'h9) begin
              mm[3:0] <= mm[3:0] + 1'b1;
            end
            else begin
              mm[3:0] <= 4'h0;
              mm[7:4] <= mm[7:4] + 1'b1;
            end
          end
          // Minute roll-over -> hour handling
          else begin
            mm <= 8'h00;
            // AM - PM switch when hour goes from 11 -> 12
            if (hh == 8'h11) begin
              pm <= ~pm;
            end
            // Hours (BCD handling)
            if (hh < 8'h12) begin
              if (hh[3:0] < 4'h9) begin
                hh[3:0] <= hh[3:0] + 1'b1;
              end
              else begin
                hh[3:0] <= 4'h0;
                hh[7:4] <= hh[7:4] + 1'b1;
              end
            end
            // 12 -> 1 roll-over
            else begin
              hh <= 8'h01;
            end
          end
        end
      end
    end
  end

endmodule