// Passive monitor: publishes only completed APB transfers.
class monitor;
  mailbox #(transaction) mon2sco;
  virtual ram_if rif;

  function new(mailbox #(transaction) mon2sco);
    this.mon2sco = mon2sco;
  endfunction

  task main();
    forever begin
      @(posedge rif.pclk);
      if (rif.presetn && rif.psel && rif.penable && rif.pready) begin
        transaction observed;
        observed = new();
        observed.paddr   = rif.paddr;
        observed.pwrite  = rif.pwrite;
        observed.pwdata  = rif.pwdata;
        observed.prdata  = rif.prdata;
        observed.pready  = rif.pready;
        observed.pslverr = rif.pslverr;
        mon2sco.put(observed);
        $display("[MON] COMPLETE addr=0x%08h write=%0b wdata=0x%08h rdata=0x%08h err=%0b",
                 observed.paddr, observed.pwrite, observed.pwdata,
                 observed.prdata, observed.pslverr);
      end
    end
  endtask
endclass
