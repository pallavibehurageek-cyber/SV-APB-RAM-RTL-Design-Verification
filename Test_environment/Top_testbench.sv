// Top-level for the original mailbox-based APB RAM testbench.
module tb_top;
  environment env;
  ram_if rif();

  apb_ram #(.DEPTH(32), .WAIT_STATES(2)) dut (
    .pclk(rif.pclk),
    .presetn(rif.presetn),
    .psel(rif.psel),
    .penable(rif.penable),
    .pwrite(rif.pwrite),
    .paddr(rif.paddr),
    .pwdata(rif.pwdata),
    .prdata(rif.prdata),
    .pready(rif.pready),
    .pslverr(rif.pslverr)
  );

  initial rif.pclk = 1'b0;
  always #10 rif.pclk = ~rif.pclk;

  initial begin
    env = new(rif);
    env.gen.count = 40;
    env.main();
  end

  initial begin
    $dumpfile("APB_RAM.vcd");
    $dumpvars(0, tb_top);
  end
endmodule
