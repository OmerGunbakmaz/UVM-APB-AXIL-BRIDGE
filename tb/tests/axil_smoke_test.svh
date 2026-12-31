class axil_smoke_test extends axil_base_test;

  `uvm_component_utils(axil_smoke_test)

  function new(string name = "axil_smoke_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    axil_base_seq::type_id::set_type_override(axil_smoke_seq::get_type());
  endfunction

  virtual function void setup_slave(apb_slave_sequence seq);
    seq.no_wait  = 1;
    seq.no_error = 1;
  endfunction

endclass
