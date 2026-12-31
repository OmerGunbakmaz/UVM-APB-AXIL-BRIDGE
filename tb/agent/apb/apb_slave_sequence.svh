class apb_slave_sequence extends uvm_sequence #(apb_sequence_item);

  `uvm_object_utils(apb_slave_sequence)

  bit no_wait;
  bit no_error;
  bit err_q[$];

  function new(string name = "apb_slave_sequence");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      req = apb_sequence_item::type_id::create("req");
      start_item(req);
      if (!req.randomize()) `uvm_error("apb_slave_sequence", "randomize failed")
      if (no_wait) req.wait_states = 0;
      if (no_error) req.slverr = 0;
      if (err_q.size() != 0) req.slverr = err_q.pop_front();
      finish_item(req);
    end
  endtask

endclass
