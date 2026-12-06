// Transaction-level APB request used by the legacy mailbox testbench.
// PADDR is a byte address: valid word locations are 0x00 through 0x7C.
class transaction;
  typedef enum { write, read, random, error } oper_type;

  randc oper_type oper;
  rand bit        pwrite;
  rand bit [31:0] paddr;
  rand bit [31:0] pwdata;

       bit [31:0] prdata;
       bit        pready;
       bit        pslverr;

  constraint c_address {
    if (oper == error) {
      paddr inside {[32'd128:32'd255]};
    } else {
      paddr inside {[32'd0:32'd124]};
      paddr[1:0] == 2'b00;
    }
  }

  constraint c_data {
    pwdata inside {[32'd1:32'hFFFF_FFFF]};
  }

  function void display(input string cls);
    $display("[%0s] oper=%0s pwrite=%0b paddr=0x%08h pwdata=0x%08h prdata=0x%08h pready=%0b pslverr=%0b",
             cls, oper.name(), pwrite, paddr, pwdata, prdata, pready, pslverr);
  endfunction

  function transaction copy();
    transaction c;
    c = new();
    c.oper    = this.oper;
    c.pwrite  = this.pwrite;
    c.paddr   = this.paddr;
    c.pwdata  = this.pwdata;
    c.prdata  = this.prdata;
    c.pready  = this.pready;
    c.pslverr = this.pslverr;
    return c;
  endfunction
endclass
