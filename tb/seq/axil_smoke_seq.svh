class axil_smoke_seq extends axil_base_seq;

  `uvm_object_utils(axil_smoke_seq)

  function new(string name = "axil_smoke_seq");
    super.new(name);
  endfunction

  virtual task body();
    write(32'h0004, 32'hA0A0_0001);
    read(32'h0004);
    write(32'h1008, 32'hA1A1_0002);
    read(32'h1008);
  endtask

endclass
