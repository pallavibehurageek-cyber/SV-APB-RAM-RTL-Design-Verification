class apb_seq_item extends uvm_sequence_item;
  `uvm_object_utils_begin(apb_seq_item)
    `uvm_field_int(PADDR, UVM_ALL_ON)
    `uvm_field_int(PWRITE, UVM_ALL_ON)
    `uvm_field_int(PWDATA, UVM_ALL_ON)
    `uvm_field_int(PRDATA, UVM_ALL_ON)
    `uvm_field_int(PSLVERR, UVM_ALL_ON)
    `uvm_field_int(wait_cycles, UVM_ALL_ON)
    `uvm_field_int(is_reset, UVM_ALL_ON)
  `uvm_object_utils_end

  rand bit [31:0] PADDR;
  rand bit        PWRITE;
  rand bit [31:0] PWDATA;
       bit [31:0] PRDATA;
       bit        PSLVERR;
       int unsigned wait_cycles;
       bit        is_reset;

  constraint c_valid_addr {
    PADDR inside {[32'd0:32'd124]};
    PADDR[1:0] == 2'b00;
  }

  function new(string name = "apb_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("PADDR=0x%08h PWRITE=%0b PWDATA=0x%08h PRDATA=0x%08h PSLVERR=%0b waits=%0d",
                     PADDR, PWRITE, PWDATA, PRDATA, PSLVERR, wait_cycles);
  endfunction
endclass
