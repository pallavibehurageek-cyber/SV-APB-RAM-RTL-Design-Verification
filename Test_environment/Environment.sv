// Environment for the original mailbox-based class testbench.
class environment;
  generator gen;
  driver drv;
  monitor mon;
  scoreboard sco;

  mailbox #(transaction) gen2drv;
  mailbox #(transaction) mon2sco;
  event nxt_sco, nxt_drv;
  virtual ram_if rif;

  function new(virtual ram_if rif);
    gen2drv = new();
    mon2sco = new();
    gen = new(gen2drv);
    drv = new(gen2drv);
    mon = new(mon2sco);
    sco = new(mon2sco);

    this.rif = rif;
    drv.rif = rif;
    mon.rif = rif;

    gen.nxt_drv = nxt_drv;
    drv.nxt_drv = nxt_drv;
    gen.nxt_sco = nxt_sco;
    sco.nxt_sco = nxt_sco;
  endfunction

  task pre_test();
    drv.reset();
  endtask

  task test();
    fork
      gen.main();
      drv.main();
      mon.main();
      sco.main();
    join_any
  endtask

  task post_test();
    wait(gen.done.triggered);
    sco.report();
    $finish;
  endtask

  task main();
    pre_test();
    test();
    post_test();
  endtask
endclass
