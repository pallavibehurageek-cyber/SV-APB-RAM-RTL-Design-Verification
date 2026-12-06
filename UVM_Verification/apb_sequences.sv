class apb_base_seq extends uvm_sequence #(apb_seq_item);
  `uvm_object_utils(apb_base_seq)

  function new(string name = "apb_base_seq");
    super.new(name);
  endfunction

  task send(bit write_op, bit [31:0] address, bit [31:0] data = 32'h0);
    apb_seq_item req;
    req = apb_seq_item::type_id::create("req");
    start_item(req);
    req.PWRITE = write_op;
    req.PADDR  = address;
    req.PWDATA = data;
    finish_item(req);
  endtask
endclass

class apb_write_read_seq extends apb_base_seq;
  `uvm_object_utils(apb_write_read_seq)
  bit [31:0] address;
  bit [31:0] data;

  function new(string name = "apb_write_read_seq");
    super.new(name);
  endfunction

  task body();
    send(1'b1, address, data);
    send(1'b0, address);
  endtask
endclass

class apb_full_memory_seq extends apb_base_seq;
  `uvm_object_utils(apb_full_memory_seq)

  function new(string name = "apb_full_memory_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] pattern;
    for (int unsigned i = 0; i < 32; i++) begin
      pattern = 32'hA500_0000 ^ (i * 32'h0101_0101);
      send(1'b1, i * 4, pattern);
    end
    for (int unsigned i = 0; i < 32; i++)
      send(1'b0, i * 4);
  endtask
endclass

class apb_data_pattern_seq extends apb_base_seq;
  `uvm_object_utils(apb_data_pattern_seq)

  function new(string name = "apb_data_pattern_seq");
    super.new(name);
  endfunction

  task body();
    for (int unsigned bit_idx = 0; bit_idx < 32; bit_idx++) begin
      send(1'b1, 32'h00, (32'h1 << bit_idx));
      send(1'b0, 32'h00);
      send(1'b1, 32'h00, ~(32'h1 << bit_idx));
      send(1'b0, 32'h00);
    end
    send(1'b1, 32'h04, 32'h0000_0000);
    send(1'b0, 32'h04);
    send(1'b1, 32'h08, 32'hFFFF_FFFF);
    send(1'b0, 32'h08);
    send(1'b1, 32'h0C, 32'hAAAA_AAAA);
    send(1'b0, 32'h0C);
    send(1'b1, 32'h10, 32'h5555_5555);
    send(1'b0, 32'h10);
  endtask
endclass

class apb_invalid_access_seq extends apb_base_seq;
  `uvm_object_utils(apb_invalid_access_seq)

  function new(string name = "apb_invalid_access_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] bad_addr[4] = '{32'h0000_0080, 32'h0000_0084,
                               32'h0000_0001, 32'h0000_007F};
    foreach (bad_addr[i]) begin
      send(1'b1, bad_addr[i], 32'hDEAD_0000 + i);
      send(1'b0, bad_addr[i]);
    end
  endtask
endclass

class apb_random_seq extends apb_base_seq;
  `uvm_object_utils(apb_random_seq)
  int unsigned num_transactions = 250;

  function new(string name = "apb_random_seq");
    super.new(name);
  endfunction

  task body();
    apb_seq_item req;
    repeat (num_transactions) begin
      req = apb_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize())
        `uvm_fatal("RAND", "APB transaction randomization failed")
      finish_item(req);
    end
  endtask
endclass

class apb_sequential_transfer_seq extends apb_base_seq;
  `uvm_object_utils(apb_sequential_transfer_seq)

  function new(string name = "apb_sequential_transfer_seq");
    super.new(name);
  endfunction

  task body();
    for (int unsigned i = 0; i < 32; i++)
      send(1'b1, i * 4, 32'hF00D_0000 | i);
    for (int unsigned i = 0; i < 32; i++)
      send(1'b0, i * 4);
  endtask
endclass
