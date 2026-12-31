class axil_coverage extends uvm_subscriber #(axil_sequence_item);

  `uvm_component_utils(axil_coverage)

  covergroup axil_cg with function sample (axil_sequence_item t, int region, int order);
    option.per_instance = 1;
    cp_access: coverpoint t.write {bins write = {1}; bins read = {0};}
    cp_region: coverpoint region {bins slave0 = {0}; bins slave1 = {1}; bins unmapped = {UNMAPPED};}
    cp_boundary: coverpoint t.addr {
      bins first0 = {32'h0000};
      bins last0 = {32'h0FFC};
      bins first1 = {32'h1000};
      bins last1 = {32'h1FFC};
      bins after1 = {32'h2000};
    }
    cp_align: coverpoint t.addr[1:0] {bins aligned = {0}; bins unaligned = {[1 : 3]};}
    cp_resp: coverpoint t.resp {bins okay = {2'b00}; bins slverr = {2'b10}; bins decerr = {2'b11};}
    cp_strb: coverpoint $countones(t.wstrb) iff (t.write) {
      bins none = {0}; bins one = {1}; bins partial = {2, 3}; bins all = {4};
    }
    cp_order: coverpoint order iff (t.write) {bins same = {0}; bins aw_first = {1}; bins w_first = {2};}
    cp_resp_wait: coverpoint t.resp_wait {bins none = {0}; bins few = {[1 : 3]}; bins many = {[4 : $]};}
    cp_overlap: coverpoint t.overlap {bins yes = {1};}

    x_access_region_resp: cross cp_access, cp_region, cp_resp{
      ignore_bins mapped_decerr = !binsof (cp_region.unmapped) && binsof (cp_resp.decerr);
      ignore_bins unmapped_other = binsof (cp_region.unmapped) && !binsof (cp_resp.decerr);
    }
  endgroup

  function new(string name = "axil_coverage", uvm_component parent);
    super.new(name, parent);
    axil_cg = new();
  endfunction

  virtual function void write(axil_sequence_item t);
    int order = 0;
    if (t.aw_wait > t.w_wait) order = 1;
    else if (t.aw_wait < t.w_wait) order = 2;
    axil_cg.sample(t, get_slave(t.addr), order);
  endfunction

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("axil_coverage", $sformatf("axil coverage %0.1f%%", axil_cg.get_inst_coverage()), UVM_LOW)
  endfunction

endclass
