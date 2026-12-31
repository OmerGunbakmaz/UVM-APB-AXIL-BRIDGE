class axil_random_seq extends axil_base_seq;

  `uvm_object_utils(axil_random_seq)

  int unsigned n_items = 500;

  function new(string name = "axil_random_seq");
    super.new(name);
  endfunction

  virtual task body();
    axil_sequence_item items[$];

    repeat (n_items) begin
      axil_sequence_item item = axil_sequence_item::type_id::create("item");
      start_item(item);
      if (!item.randomize()) `uvm_error("axil_random_seq", "randomize failed")
      finish_item(item);
      items.push_back(item);
    end

    foreach (items[i]) wait (items[i].done);
  endtask

endclass
