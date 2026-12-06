class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)

  virtual apb_if vif;
  uvm_analysis_port #(apb_seq_item) ap;

  function new(string name = "apb_monitor", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "APB virtual interface was not configured")
  endfunction

  task run_phase(uvm_phase phase);
    fork
      monitor_resets();
      monitor_transfers();
    join
  endtask

  task monitor_resets();
    forever begin
      @(negedge vif.PRESETn);
      begin
        apb_seq_item reset_item;
        reset_item = apb_seq_item::type_id::create("reset_item");
        reset_item.is_reset = 1'b1;
        ap.write(reset_item);
        `uvm_info("APB_MON", "Reset observed; scoreboard reset event published", UVM_LOW)
      end
    end
  endtask

  task monitor_transfers();
    int unsigned wait_count;
    wait_count = 0;

    forever begin
      @(vif.mon_cb);
      if (vif.mon_cb.PRESETn !== 1'b1) begin
        wait_count = 0;
      end else if (vif.mon_cb.PSEL && !vif.mon_cb.PENABLE) begin
        wait_count = 0;
      end else if (vif.mon_cb.PSEL && vif.mon_cb.PENABLE &&
                   (vif.mon_cb.PREADY !== 1'b1)) begin
        wait_count++;
      end else if (vif.mon_cb.PSEL && vif.mon_cb.PENABLE &&
                   (vif.mon_cb.PREADY === 1'b1)) begin
        apb_seq_item tr;
        tr = apb_seq_item::type_id::create("tr");
        tr.PADDR       = vif.mon_cb.PADDR;
        tr.PWRITE      = vif.mon_cb.PWRITE;
        tr.PWDATA      = vif.mon_cb.PWDATA;
        tr.PRDATA      = vif.mon_cb.PRDATA;
        tr.PSLVERR     = vif.mon_cb.PSLVERR;
        tr.wait_cycles = wait_count;
        tr.is_reset    = 1'b0;
        ap.write(tr);
        `uvm_info("APB_MON", tr.convert2string(), UVM_MEDIUM)
        wait_count = 0;
      end
    end
  endtask
endclass
