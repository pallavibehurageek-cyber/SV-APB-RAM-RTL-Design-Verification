class apb_driver extends uvm_driver #(apb_seq_item);
  `uvm_component_utils(apb_driver)

  virtual apb_if vif;
  int unsigned max_wait_cycles = 100;

  function new(string name = "apb_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "APB virtual interface was not configured")
    void'(uvm_config_db#(int unsigned)::get(this, "", "max_wait_cycles", max_wait_cycles));
  endfunction

  task run_phase(uvm_phase phase);
    apb_seq_item req;

    // Initialize clocking-block outputs on a clocking event to avoid
    // driving clockvars from an arbitrary simulation time slot.
    @(vif.drv_cb);
    vif.drv_cb.PSEL    <= 1'b0;
    vif.drv_cb.PENABLE <= 1'b0;
    vif.drv_cb.PWRITE  <= 1'b0;
    vif.drv_cb.PADDR   <= '0;
    vif.drv_cb.PWDATA  <= '0;

    wait (vif.PRESETn === 1'b1);
    forever begin
      seq_item_port.get_next_item(req);
      drive_transfer(req);
      seq_item_port.item_done();
    end
  endtask

  task drive_transfer(apb_seq_item req);
    int unsigned timeout_count;
    req.wait_cycles = 0;

    // SETUP phase
    @(vif.drv_cb);
    vif.drv_cb.PSEL    <= 1'b1;
    vif.drv_cb.PENABLE <= 1'b0;
    vif.drv_cb.PADDR   <= req.PADDR;
    vif.drv_cb.PWRITE  <= req.PWRITE;
    vif.drv_cb.PWDATA  <= req.PWDATA;

    // ACCESS phase
    @(vif.drv_cb);
    vif.drv_cb.PENABLE <= 1'b1;

    timeout_count = 0;
    do begin
      @(vif.drv_cb);
      if (vif.drv_cb.PREADY !== 1'b1) begin
        req.wait_cycles++;
        timeout_count++;
        if (timeout_count >= max_wait_cycles)
          `uvm_fatal("APB_TIMEOUT", $sformatf("PREADY timeout at address 0x%08h", req.PADDR))
      end
    end while (vif.drv_cb.PREADY !== 1'b1);

    req.PRDATA  = vif.drv_cb.PRDATA;
    req.PSLVERR = vif.drv_cb.PSLVERR;

    // Return to IDLE before the next independent transfer.
    vif.drv_cb.PSEL    <= 1'b0;
    vif.drv_cb.PENABLE <= 1'b0;
    vif.drv_cb.PWRITE  <= 1'b0;
    vif.drv_cb.PADDR   <= '0;
    vif.drv_cb.PWDATA  <= '0;
  endtask
endclass
