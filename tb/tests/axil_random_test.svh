class axil_random_test extends axil_base_test;

  `uvm_component_utils(axil_random_test)

  function new(string name = "axil_random_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    axil_base_seq::type_id::set_type_override(axil_random_seq::get_type());
  endfunction

endclass
