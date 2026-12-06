class apb_coverage extends uvm_subscriber #(apb_seq_item);
  `uvm_component_utils(apb_coverage)

  apb_seq_item sample_tr;

  covergroup apb_cg;
    option.per_instance = 1;

    cp_direction: coverpoint sample_tr.PWRITE {
      bins read_op  = {1'b0};
      bins write_op = {1'b1};
    }

    cp_validity: coverpoint ((sample_tr.PADDR[1:0] == 2'b00) &&
                             (sample_tr.PADDR <= 32'd124)) {
      bins valid_access   = {1'b1};
      bins invalid_access = {1'b0};
    }

    cp_word_index: coverpoint (sample_tr.PADDR[6:2])
      iff ((sample_tr.PADDR[1:0] == 2'b00) && (sample_tr.PADDR <= 32'd124)) {
      bins each_word[] = {[0:31]};
    }

    cp_error: coverpoint sample_tr.PSLVERR {
      bins no_error = {1'b0};
      bins error    = {1'b1};
    }

    cp_wait_states: coverpoint sample_tr.wait_cycles {
      bins zero_wait  = {0};
      bins one_wait   = {1};
      bins multi_wait = {[2:100]};
    }

    cp_write_data: coverpoint sample_tr.PWDATA
      iff (sample_tr.PWRITE && !sample_tr.PSLVERR) {
      bins all_zero       = {32'h0000_0000};
      bins all_one        = {32'hFFFF_FFFF};
      bins alternating_a = {32'hAAAA_AAAA};
      bins alternating_5 = {32'h5555_5555};
      bins other_data     = default;
    }

    cp_data_popcount: coverpoint $countones(sample_tr.PWDATA)
      iff (sample_tr.PWRITE && !sample_tr.PSLVERR) {
      bins zero_bits = {0};
      bins one_bit   = {1};
      bins two_bits  = {2};
      bins sparse    = {[3:8]};
      bins dense     = {[9:31]};
      bins all_ones  = {32};
    }

    cross_word_direction: cross cp_word_index, cp_direction;
    cross_wait_direction: cross cp_wait_states, cp_direction;
    cross_error_direction: cross cp_error, cp_direction;
  endgroup

  function new(string name = "apb_coverage", uvm_component parent);
    super.new(name, parent);
    apb_cg = new();
  endfunction

  function void write(apb_seq_item t);
    if (t.is_reset)
      return;
    sample_tr = t;
    apb_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("APB_COV", $sformatf("APB RAM functional coverage: %0.2f%%", apb_cg.get_coverage()), UVM_NONE)
    `uvm_info("APB_COV", $sformatf("Word x direction cross: %0.2f%%", apb_cg.cross_word_direction.get_coverage()), UVM_NONE)
    `uvm_info("APB_COV", $sformatf("Wait x direction cross: %0.2f%%", apb_cg.cross_wait_direction.get_coverage()), UVM_NONE)
  endfunction
endclass
