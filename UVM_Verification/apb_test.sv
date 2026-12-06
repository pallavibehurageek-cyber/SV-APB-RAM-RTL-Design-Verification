class apb_full_test extends uvm_test;
  `uvm_component_utils(apb_full_test)

  apb_env env;
  virtual apb_if vif;

  function new(string name = "apb_full_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_env::type_id::create("env", this);
    if (!uvm_config_db#(virtual apb_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "APB virtual interface not found in test")
  endfunction

  task run_phase(uvm_phase phase);
    apb_write_read_seq reset_prep;
    apb_read_seq reset_read;
    apb_full_memory_seq full_mem;
    apb_data_pattern_seq patterns;
    apb_invalid_access_seq invalid_access;
    apb_sequential_transfer_seq sequential;
    apb_random_seq random_seq;

    phase.raise_objection(this);
    wait (vif.PRESETn === 1'b1);

    // Prove a known value is stored before a mid-test reset.
    reset_prep = apb_write_read_seq::type_id::create("reset_prep");
    reset_prep.address = 32'h00;
    reset_prep.data = 32'hDEAD_BEEF;
    reset_prep.start(env.agent.sequencer);

    // Assert reset between transfers, then check that the memory was cleared.
    @(negedge vif.PCLK);
    vif.PRESETn = 1'b0;
    repeat (3) @(negedge vif.PCLK);
    vif.PRESETn = 1'b1;
    repeat (2) @(posedge vif.PCLK);

    reset_read = apb_read_seq::type_id::create("reset_read");
    reset_read.address = 32'h00;
    reset_read.start(env.agent.sequencer);

    full_mem = apb_full_memory_seq::type_id::create("full_mem");
    full_mem.start(env.agent.sequencer);

    patterns = apb_data_pattern_seq::type_id::create("patterns");
    patterns.start(env.agent.sequencer);

    invalid_access = apb_invalid_access_seq::type_id::create("invalid_access");
    invalid_access.start(env.agent.sequencer);

    sequential = apb_sequential_transfer_seq::type_id::create("sequential");
    sequential.start(env.agent.sequencer);

    random_seq = apb_random_seq::type_id::create("random_seq");
    random_seq.num_transactions = 250;
    random_seq.start(env.agent.sequencer);

    // Allow the passive monitor/scoreboard to consume the final completed transfer.
    repeat (2) @(posedge vif.PCLK);
    phase.drop_objection(this);
  endtask
endclass
