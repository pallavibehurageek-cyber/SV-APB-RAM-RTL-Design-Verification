class apb_read_seq extends apb_base_seq;
  `uvm_object_utils(apb_read_seq)
  bit [31:0] address;

  function new(string name = "apb_read_seq");
    super.new(name);
  endfunction

  task body();
    send(1'b0, address);
  endtask
endclass
