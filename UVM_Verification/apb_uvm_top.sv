module apb_uvm_top #(
  parameter int unsigned WAIT_STATES = 2
);
  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  import apb_pkg::*;

  logic PCLK = 1'b0;
  always #5 PCLK = ~PCLK;

  apb_if vif(PCLK);

  apb_ram #(
    .DEPTH(32),
    .WAIT_STATES(WAIT_STATES)
  ) dut (
    .pclk(PCLK),
    .presetn(vif.PRESETn),
    .psel(vif.PSEL),
    .penable(vif.PENABLE),
    .pwrite(vif.PWRITE),
    .paddr(vif.PADDR),
    .pwdata(vif.PWDATA),
    .prdata(vif.PRDATA),
    .pready(vif.PREADY),
    .pslverr(vif.PSLVERR)
  );

  apb_ram_sva #(.DEPTH(32)) protocol_checks (
    .PCLK(PCLK),
    .PRESETn(vif.PRESETn),
    .PSEL(vif.PSEL),
    .PENABLE(vif.PENABLE),
    .PWRITE(vif.PWRITE),
    .PADDR(vif.PADDR),
    .PWDATA(vif.PWDATA),
    .PREADY(vif.PREADY),
    .PSLVERR(vif.PSLVERR)
  );

  initial begin
    vif.PRESETn = 1'b0;
    vif.PSEL = 1'b0;
    vif.PENABLE = 1'b0;
    vif.PWRITE = 1'b0;
    vif.PADDR = '0;
    vif.PWDATA = '0;
    repeat (5) @(negedge PCLK);
    vif.PRESETn = 1'b1;
  end

  initial begin
    uvm_config_db#(virtual apb_if)::set(null, "*", "vif", vif);
    run_test("apb_full_test");
  end
endmodule
