// Simulator-independent APB RAM smoke test (no UVM dependency).
// Run with WAIT_STATES=0, 1 and 2 to check all supported latency modes.
module apb_ram_smoke_tb #(
  parameter integer WAIT_STATES = 2
);
  timeunit 1ns;
  timeprecision 1ps;

  logic        pclk;
  logic        presetn;
  logic        psel;
  logic        penable;
  logic        pwrite;
  logic [31:0] paddr;
  logic [31:0] pwdata;
  logic [31:0] prdata;
  logic        pready;
  logic        pslverr;

  integer i;
  integer observed_waits;
  logic [31:0] pattern;

  apb_ram #(
    .DEPTH(32),
    .WAIT_STATES(WAIT_STATES)
  ) dut (
    .pclk(pclk),
    .presetn(presetn),
    .psel(psel),
    .penable(penable),
    .pwrite(pwrite),
    .paddr(paddr),
    .pwdata(pwdata),
    .prdata(prdata),
    .pready(pready),
    .pslverr(pslverr)
  );

  initial pclk = 1'b0;
  always #5 pclk = ~pclk;

  // Executes one complete SETUP/ACCESS transfer. The master holds all
  // request signals until the rising edge on which PREADY is sampled high.
  task automatic apb_transfer(
    input  logic        write_op,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    input  logic        expect_error,
    input  logic [31:0] expected_read_data,
    output integer      wait_cycles_seen
  );
    integer guard;
    begin
      wait_cycles_seen = 0;

      @(negedge pclk);
      psel    = 1'b1;
      penable = 1'b0;
      pwrite  = write_op;
      paddr   = address;
      pwdata  = write_data;
      #1;

      if (pready !== 1'b0 || pslverr !== 1'b0)
        $fatal(1, "Response asserted during SETUP at address 0x%08h", address);

      @(negedge pclk);
      penable = 1'b1;
      #1;

      guard = 0;
      while (pready !== 1'b1) begin
        if (pslverr !== 1'b0)
          $fatal(1, "PSLVERR asserted before PREADY at address 0x%08h", address);

        wait_cycles_seen = wait_cycles_seen + 1;
        guard = guard + 1;
        if (guard > WAIT_STATES + 1)
          $fatal(1, "PREADY timeout at address 0x%08h", address);

        @(negedge pclk);
        #1;
      end

      if (pslverr !== expect_error)
        $fatal(1, "PSLVERR mismatch at 0x%08h: expected %0b, got %0b",
               address, expect_error, pslverr);

      if (!write_op && !expect_error && prdata !== expected_read_data)
        $fatal(1, "Read mismatch at 0x%08h: expected 0x%08h, got 0x%08h",
               address, expected_read_data, prdata);

      if (wait_cycles_seen != WAIT_STATES)
        $fatal(1, "Wait-state mismatch at 0x%08h: expected %0d, observed %0d",
               address, WAIT_STATES, wait_cycles_seen);

      // Complete the APB transfer on the next active clock edge.
      @(posedge pclk);
      #1;
      @(negedge pclk);
      psel    = 1'b0;
      penable = 1'b0;
      pwrite  = 1'b0;
      paddr   = '0;
      pwdata  = '0;
      #1;

      if (pready !== 1'b0 || pslverr !== 1'b0)
        $fatal(1, "Response remained active after transfer completion");
    end
  endtask

  initial begin
    presetn = 1'b0;
    psel = 1'b0;
    penable = 1'b0;
    pwrite = 1'b0;
    paddr = '0;
    pwdata = '0;

    if (WAIT_STATES < 0)
      $fatal(1, "WAIT_STATES cannot be negative");

    repeat (4) @(negedge pclk);
    presetn = 1'b1;

    // Reset must leave the reference word contents at zero.
    apb_transfer(1'b0, 32'h0000_0000, 32'h0, 1'b0,
                 32'h0000_0000, observed_waits);

    // Write and read every implemented RAM location.
    for (i = 0; i < 32; i = i + 1) begin
      pattern = 32'hC0DE_0000 ^ (i * 32'h0101_0101);
      apb_transfer(1'b1, i * 4, pattern, 1'b0, 32'h0,
                   observed_waits);
    end

    for (i = 0; i < 32; i = i + 1) begin
      pattern = 32'hC0DE_0000 ^ (i * 32'h0101_0101);
      apb_transfer(1'b0, i * 4, 32'h0, 1'b0, pattern,
                   observed_waits);
    end

    // Invalid aligned, unaligned, upper-bound and high-address accesses.
    apb_transfer(1'b1, 32'h0000_0080, 32'hDEAD_BEEF, 1'b1,
                 32'h0, observed_waits);
    apb_transfer(1'b0, 32'h0000_0080, 32'h0, 1'b1,
                 32'h0, observed_waits);
    apb_transfer(1'b1, 32'h0000_0001, 32'h1234_5678, 1'b1,
                 32'h0, observed_waits);
    apb_transfer(1'b0, 32'h0000_007F, 32'h0, 1'b1,
                 32'h0, observed_waits);
    apb_transfer(1'b0, 32'hFFFF_FFFC, 32'h0, 1'b1,
                 32'h0, observed_waits);

    // Invalid writes must not disturb a valid RAM location.
    pattern = 32'hC0DE_0000;
    apb_transfer(1'b0, 32'h0000_0000, 32'h0, 1'b0, pattern,
                 observed_waits);

    $display("PASS: APB RAM smoke test completed (WAIT_STATES=%0d)", WAIT_STATES);
    $finish;
  end
endmodule
