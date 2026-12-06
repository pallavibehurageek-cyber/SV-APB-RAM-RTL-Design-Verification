// APB master driver for the legacy mailbox-based environment.
class driver;
  transaction t;
  mailbox #(transaction) gen2drv;
  event nxt_drv;
  virtual ram_if rif;

  function new(mailbox #(transaction) gen2drv);
    this.gen2drv = gen2drv;
  endfunction

  task reset();
    @(negedge rif.pclk);
    rif.presetn = 1'b0;
    rif.psel = 1'b0;
    rif.penable = 1'b0;
    rif.paddr = '0;
    rif.pwdata = '0;
    rif.pwrite = 1'b0;
    repeat (4) @(negedge rif.pclk);
    rif.presetn = 1'b1;
    repeat (2) @(negedge rif.pclk);
    $display("[DRV] Reset completed");
  endtask

  task drive_transfer(input bit write_op,
                      input bit [31:0] address,
                      input bit [31:0] data);
    @(negedge rif.pclk);
    rif.psel = 1'b1;
    rif.penable = 1'b0;
    rif.pwrite = write_op;
    rif.paddr = address;
    rif.pwdata = data;

    // SETUP is followed by ACCESS.
    @(negedge rif.pclk);
    rif.penable = 1'b1;

    // Hold all control/data signals until the completed handshake.
    do begin
      @(posedge rif.pclk);
    end while (rif.pready !== 1'b1);

    // Leave the bus idle after the response has been sampled.
    @(negedge rif.pclk);
    rif.psel = 1'b0;
    rif.penable = 1'b0;
    rif.pwrite = 1'b0;
  endtask

  task main();
    forever begin
      gen2drv.get(t);
      case (t.oper)
        transaction::write: begin
          drive_transfer(1'b1, t.paddr, t.pwdata);
          $display("[DRV] WRITE addr=0x%08h data=0x%08h", t.paddr, t.pwdata);
        end
        transaction::read: begin
          drive_transfer(1'b0, t.paddr, 32'h0);
          $display("[DRV] READ addr=0x%08h", t.paddr);
        end
        transaction::random: begin
          drive_transfer(t.pwrite, t.paddr, t.pwdata);
          $display("[DRV] RANDOM transfer addr=0x%08h", t.paddr);
        end
        transaction::error: begin
          drive_transfer(t.pwrite, t.paddr, t.pwdata);
          $display("[DRV] INVALID-address transfer addr=0x%08h", t.paddr);
        end
      endcase
      ->nxt_drv;
    end
  endtask
endclass
