class axil_error_test extends axil_base_test;

  `uvm_component_utils(axil_error_test)

  function new(string name = "axil_error_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    axil_base_seq::type_id::set_type_override(axil_error_seq::get_type());
  endfunction

  virtual function void setup_slave(apb_slave_sequence seq);
    seq.no_error = 1;
    seq.err_q    = '{0, 1, 0, 0, 1, 0};
  endfunction

endclass
