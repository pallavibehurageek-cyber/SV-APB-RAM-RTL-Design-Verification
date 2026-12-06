// Reference-memory scoreboard for the legacy mailbox-based environment.
class scoreboard;
  transaction t;
  mailbox #(transaction) mon2sco;
  event nxt_sco;

  bit [31:0] expected_mem [0:31];
  int unsigned total_count;
  int unsigned pass_count;
  int unsigned fail_count;

  function new(mailbox #(transaction) mon2sco);
    this.mon2sco = mon2sco;
    foreach (expected_mem[i]) expected_mem[i] = '0;
    total_count = 0;
    pass_count = 0;
    fail_count = 0;
  endfunction

  function bit valid_address(bit [31:0] address);
    return (address[1:0] == 2'b00) && (address <= 32'd124);
  endfunction

  task main();
    forever begin
      mon2sco.get(t);
      total_count++;

      if (!valid_address(t.paddr)) begin
        if (t.pslverr === 1'b1) begin
          pass_count++;
          $display("[SCO] PASS invalid address 0x%08h returned PSLVERR", t.paddr);
        end else begin
          fail_count++;
          $error("[SCO] FAIL invalid address 0x%08h did not return PSLVERR", t.paddr);
        end
      end else if (t.pslverr !== 1'b0) begin
        fail_count++;
        $error("[SCO] FAIL valid address 0x%08h returned PSLVERR", t.paddr);
      end else if (t.pwrite) begin
        expected_mem[t.paddr[6:2]] = t.pwdata;
        pass_count++;
        $display("[SCO] PASS write model[%0d] <= 0x%08h", t.paddr[6:2], t.pwdata);
      end else begin
        if (t.prdata === expected_mem[t.paddr[6:2]]) begin
          pass_count++;
          $display("[SCO] PASS read addr=0x%08h data=0x%08h", t.paddr, t.prdata);
        end else begin
          fail_count++;
          $error("[SCO] FAIL read addr=0x%08h expected=0x%08h actual=0x%08h",
                 t.paddr, expected_mem[t.paddr[6:2]], t.prdata);
        end
      end

      ->nxt_sco;
    end
  endtask

  task report();
    $display("========== LEGACY SCOREBOARD SUMMARY ==========");
    $display("Transactions : %0d", total_count);
    $display("PASS         : %0d", pass_count);
    $display("FAIL         : %0d", fail_count);
    $display("===============================================");
    if (fail_count != 0)
      $fatal(1, "Legacy APB testbench failed with %0d mismatches", fail_count);
  endtask
endclass
