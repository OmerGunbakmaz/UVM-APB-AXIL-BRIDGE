class axil_base_seq extends uvm_sequence #(axil_sequence_item);

  `uvm_object_utils(axil_base_seq)

  function new(string name = "axil_base_seq");
    super.new(name);
  endfunction

  task send(bit write, bit [31:0] addr, bit [31:0] wdata = 0, bit [3:0] wstrb = 4'hF);
    axil_sequence_item item = axil_sequence_item::type_id::create("item");
    start_item(item);
    item.write = write;
    item.addr  = addr;
    item.wdata = wdata;
    item.wstrb = wstrb;
    finish_item(item);
    wait (item.done);
  endtask

  task write(bit [31:0] addr, bit [31:0] wdata, bit [3:0] wstrb = 4'hF);
    send(1, addr, wdata, wstrb);
  endtask

  task read(bit [31:0] addr);
    send(0, addr);
  endtask

endclass
