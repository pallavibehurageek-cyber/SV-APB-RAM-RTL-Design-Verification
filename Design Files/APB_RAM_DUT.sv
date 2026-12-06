// APB3-compatible 32 x 32-bit RAM slave.
// Address map: byte addresses 0x00, 0x04, ... 0x7C.
// WAIT_STATES controls the number of ACCESS cycles with PREADY low.
module apb_ram #(
  parameter int unsigned DEPTH       = 32,
  parameter int unsigned WAIT_STATES = 2
) (
  input  logic        pclk,
  input  logic        presetn,
  input  logic        psel,
  input  logic        penable,
  input  logic        pwrite,
  input  logic [31:0] paddr,
  input  logic [31:0] pwdata,
  output logic [31:0] prdata,
  output logic        pready,
  output logic        pslverr
);

  localparam int ADDR_INDEX_W = (DEPTH > 1) ? $clog2(DEPTH) : 1;
  localparam int WAIT_COUNT_W = (WAIT_STATES > 0) ? $clog2(WAIT_STATES + 1) : 1;

  logic [31:0] mem [0:DEPTH-1];
  logic [WAIT_COUNT_W-1:0] wait_count;
  logic addr_valid;
  logic [ADDR_INDEX_W-1:0] word_index;
  logic access_phase;

  assign access_phase = psel && penable;
  assign addr_valid = (paddr[1:0] == 2'b00) && (paddr < (DEPTH * 4));
  assign word_index = paddr[ADDR_INDEX_W+1:2];

  // APB response signals are asserted only during ACCESS.
  // PSLVERR is meaningful only when PREADY is high.
  always_comb begin
    prdata = 32'h0000_0000;
    pready = 1'b0;
    pslverr = 1'b0;

    if (presetn && access_phase && (wait_count == '0)) begin
      pready = 1'b1;
      if (!addr_valid) begin
        pslverr = 1'b1;
      end else if (!pwrite) begin
        prdata = mem[word_index];
      end
    end
  end

  // A setup phase loads the configured wait-state count.
  // A write is committed exactly when the access phase completes.
  always_ff @(posedge pclk or negedge presetn) begin
    if (!presetn) begin
      wait_count <= '0;
      for (int i = 0; i < DEPTH; i++)
        mem[i] <= 32'h0000_0000;
    end else begin
      if (psel && !penable) begin
        wait_count <= WAIT_STATES[WAIT_COUNT_W-1:0];
      end else if (access_phase) begin
        if (wait_count != '0) begin
          wait_count <= wait_count - 1'b1;
        end else if (pready && !pslverr && pwrite) begin
          mem[word_index] <= pwdata;
        end
      end else begin
        wait_count <= '0;
      end
    end
  end

  initial begin
    if (DEPTH < 1)
      $fatal(1, "DEPTH must be at least 1");
    if (WAIT_STATES < 0)
      $fatal(1, "WAIT_STATES cannot be negative");
  end

endmodule
