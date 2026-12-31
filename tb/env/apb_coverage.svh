class apb_coverage extends uvm_subscriber #(apb_sequence_item);

  `uvm_component_utils(apb_coverage)

  covergroup apb_cg with function sample (apb_sequence_item t);
    option.per_instance = 1;
    cp_slave: coverpoint t.slave_id {bins slave[] = {[0 : NUM_SLAVES - 1]};}
    cp_access: coverpoint t.write {bins write = {1}; bins read = {0};}
    cp_wait: coverpoint t.wait_states {bins none = {0}; bins few = {[1 : 3]}; bins many = {[4 : $]};}
    cp_slverr: coverpoint t.slverr {bins ok = {0}; bins error = {1};}

    x_slave_access_slverr: cross cp_slave, cp_access, cp_slverr;
    x_slave_wait: cross cp_slave, cp_wait;
  endgroup

  function new(string name = "apb_coverage", uvm_component parent);
    super.new(name, parent);
    apb_cg = new();
  endfunction

  virtual function void write(apb_sequence_item t);
    apb_cg.sample(t);
  endfunction

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("apb_coverage", $sformatf("apb coverage %0.1f%%", apb_cg.get_inst_coverage()), UVM_LOW)
  endfunction

endclass
