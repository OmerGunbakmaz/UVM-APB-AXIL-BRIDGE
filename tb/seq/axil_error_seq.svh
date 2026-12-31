class axil_error_seq extends axil_base_seq;

  `uvm_object_utils(axil_error_seq)

  function new(string name = "axil_error_seq");
    super.new(name);
  endfunction

  virtual task body();
    bit [31:0] boundary[] = '{32'h0000, 32'h0FFC, 32'h1000, 32'h1FFC, 32'h2000};
    bit [31:0] unaligned[] = '{32'h0006, 32'h0FFF, 32'h1001, 32'h1FFF, 32'h2002};
    bit [31:0] unmapped[] = '{32'h0001_0000, 32'h8000_0000, 32'hFFFF_FFFC};

    for (int s = 0; s < 2; s++) begin
      for (int i = 0; i < 3; i++) write(s * 32'h1000 + 32'h100 + 4 * i, $urandom());
      for (int i = 0; i < 3; i++) read(s * 32'h1000 + 32'h100 + 4 * i);
    end

    foreach (boundary[i]) write_read(boundary[i]);
    foreach (unaligned[i]) write_read(unaligned[i]);
    foreach (unmapped[i]) write_read(unmapped[i]);

    write(32'h0010, 32'hDEAD_0001, 4'b0000);
    write(32'h2000, 32'hDEAD_0002, 4'b0000);
    write_read(32'h0010);
  endtask

  task write_read(bit [31:0] addr);
    write(addr, $urandom());
    read(addr);
  endtask

endclass
