// Transaction generator for the legacy mailbox-based environment.
// It waits for the scoreboard acknowledgement before issuing the next item.
class generator;
  transaction t;
  mailbox #(transaction) gen2drv;
  int count = 0;
  event done;
  event nxt_drv, nxt_sco;

  function new(mailbox #(transaction) gen2drv);
    this.gen2drv = gen2drv;
    t = new();
  endfunction

  task main();
    repeat (count) begin
      if (!t.randomize())
        $fatal(1, "[GEN] Transaction randomization failed");
      gen2drv.put(t.copy());
      t.display("GEN");
      // The monitor/scoreboard acknowledgement serializes transfers.
      @(nxt_sco);
      $display("-----------------------------------------------");
    end
    ->done;
  endtask
endclass
