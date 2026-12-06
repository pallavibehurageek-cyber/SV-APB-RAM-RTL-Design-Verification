class apb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(apb_scoreboard)

  uvm_analysis_imp #(apb_seq_item, apb_scoreboard) analysis_export;
  logic [31:0] expected_mem [0:31];
  int unsigned total_count;
  int unsigned reset_count;
  int unsigned pass_count;
  int unsigned fail_count;

  function new(string name = "apb_scoreboard", uvm_component parent);
    super.new(name, parent);
    total_count = 0;
    reset_count = 0;
    pass_count = 0;
    fail_count = 0;
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    analysis_export = new("analysis_export", this);
    clear_model();
  endfunction

  function void clear_model();
    foreach (expected_mem[i])
      expected_mem[i] = 32'h0000_0000;
  endfunction

  function bit valid_address(logic [31:0] address);
    return (address[1:0] == 2'b00) && (address <= 32'd124);
  endfunction

  function void write(apb_seq_item tr);
    int unsigned index;

    // A reset event is reported separately and is not counted as an APB
    // transaction. The reference model follows the DUT's reset behavior.
    if (tr.is_reset) begin
      reset_count++;
      clear_model();
      `uvm_info("APB_SCB", "Reference RAM cleared after reset", UVM_LOW)
      return;
    end

    total_count++;

    if (!valid_address(tr.PADDR)) begin
      if (tr.PSLVERR === 1'b1) begin
        pass_count++;
        `uvm_info("APB_SCB", $sformatf("PASS: invalid address 0x%08h returned PSLVERR", tr.PADDR), UVM_MEDIUM)
      end else begin
        fail_count++;
        `uvm_error("APB_SCB", $sformatf("FAIL: invalid address 0x%08h did not return PSLVERR", tr.PADDR))
      end
      return;
    end

    if (tr.PSLVERR !== 1'b0) begin
      fail_count++;
      `uvm_error("APB_SCB", $sformatf("FAIL: valid address 0x%08h returned PSLVERR", tr.PADDR))
      return;
    end

    index = tr.PADDR[6:2];
    if (tr.PWRITE) begin
      expected_mem[index] = tr.PWDATA;
      pass_count++;
      `uvm_info("APB_SCB", $sformatf("WRITE model[%0d] <= 0x%08h", index, tr.PWDATA), UVM_HIGH)
    end else begin
      if (tr.PRDATA === expected_mem[index]) begin
        pass_count++;
        `uvm_info("APB_SCB", $sformatf("READ PASS addr=0x%08h data=0x%08h", tr.PADDR, tr.PRDATA), UVM_HIGH)
      end else begin
        fail_count++;
        `uvm_error("APB_SCB", $sformatf("READ MISMATCH addr=0x%08h expected=0x%08h actual=0x%08h",
                                        tr.PADDR, expected_mem[index], tr.PRDATA))
      end
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("APB_SCB", "========== SCOREBOARD SUMMARY ==========", UVM_NONE)
    `uvm_info("APB_SCB", $sformatf("Observed transactions : %0d", total_count), UVM_NONE)
    `uvm_info("APB_SCB", $sformatf("Reset events          : %0d", reset_count), UVM_NONE)
    `uvm_info("APB_SCB", $sformatf("Passing checks        : %0d", pass_count), UVM_NONE)
    `uvm_info("APB_SCB", $sformatf("Failing checks        : %0d", fail_count), UVM_NONE)
    if (fail_count != 0)
      `uvm_fatal("APB_SCB", $sformatf("APB RAM verification failed with %0d failing checks", fail_count))
    else
      `uvm_info("APB_SCB", "All observed APB RAM checks passed", UVM_NONE)
  endfunction
endclass
