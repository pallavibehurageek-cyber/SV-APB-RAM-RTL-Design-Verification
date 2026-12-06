interface apb_if(input logic PCLK);
  logic        PRESETn;
  logic        PSEL;
  logic        PENABLE;
  logic        PWRITE;
  logic [31:0] PADDR;
  logic [31:0] PWDATA;
  logic [31:0] PRDATA;
  logic        PREADY;
  logic        PSLVERR;

  clocking drv_cb @(posedge PCLK);
    default input #1step output #0;
    output PSEL, PENABLE, PWRITE, PADDR, PWDATA;
    input  PRESETn, PRDATA, PREADY, PSLVERR;
  endclocking

  clocking mon_cb @(posedge PCLK);
    default input #1step;
    input PRESETn, PSEL, PENABLE, PWRITE, PADDR, PWDATA;
    input PRDATA, PREADY, PSLVERR;
  endclocking

  modport DUT (
    input PCLK, PRESETn, PSEL, PENABLE, PWRITE, PADDR, PWDATA,
    output PRDATA, PREADY, PSLVERR
  );
endinterface
