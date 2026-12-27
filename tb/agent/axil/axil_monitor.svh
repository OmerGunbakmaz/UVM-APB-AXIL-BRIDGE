class axil_monitor extends uvm_monitor;

  `uvm_component_utils(axil_monitor)
  uvm_analysis_port #(axil_sequence_item) ap;
  virtual axil_if vif;

  axil_sequence_item aw_q[$], w_q[$], ar_q[$];

  function new(string name = "axil_monitor", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (vif == null) `uvm_fatal("axil_monitor", "vif is null!")
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(vif.mon_cb);
      if (vif.rst_n !== 1'b1) continue;
      collect_requests();
      collect_responses();
    end
  endtask

  function void collect_requests();
    axil_sequence_item item;
    //aw
    if (vif.mon_cb.awvalid === 1'b1 && vif.mon_cb.awready === 1'b1) begin
      item = axil_sequence_item::type_id::create("item");
      item.addr = vif.mon_cb.awaddr;
      item.prot = vif.mon_cb.awprot;
      aw_q.push_back(item);
    end
    //w
    if (vif.mon_cb.wvalid === 1'b1 && vif.mon_cb.wready === 1'b1) begin
      item = axil_sequence_item::type_id::create("item");
      item.wdata = vif.mon_cb.wdata;
      item.wstrb = vif.mon_cb.wstrb;
      w_q.push_back(item);
    end
    //ar
    if (vif.mon_cb.arvalid === 1'b1 && vif.mon_cb.arready === 1'b1) begin
      item = axil_sequence_item::type_id::create("item");
      item.addr = vif.mon_cb.araddr;
      item.prot = vif.mon_cb.arprot;
      ar_q.push_back(item);
    end
  endfunction

  function void collect_responses();
    axil_sequence_item item, w_item;
    //b
    if (vif.mon_cb.bvalid === 1'b1 && vif.mon_cb.bready === 1'b1) begin
      if (aw_q.size() == 0 || w_q.size() == 0) `uvm_error("axil_monitor", "B response without a pending write")
      else begin
        item       = aw_q.pop_front();
        w_item     = w_q.pop_front();
        item.write = 1'b1;
        item.wdata = w_item.wdata;
        item.wstrb = w_item.wstrb;
        item.resp  = vif.mon_cb.bresp;
        `uvm_info("axil_monitor", item.convert2string(), UVM_HIGH)
        ap.write(item);
      end
    end
    //r
    if (vif.mon_cb.rvalid === 1'b1 && vif.mon_cb.rready === 1'b1) begin
      if (ar_q.size() == 0) `uvm_error("axil_monitor", "R response without a pending read")
      else begin
        item       = ar_q.pop_front();
        item.write = 1'b0;
        item.rdata = vif.mon_cb.rdata;
        item.resp  = vif.mon_cb.rresp;
        `uvm_info("axil_monitor", item.convert2string(), UVM_HIGH)
        ap.write(item);
      end
    end
  endfunction

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (aw_q.size() != 0 || w_q.size() != 0 || ar_q.size() != 0)
      `uvm_error("axil_monitor", $sformatf(
                 "requests without a response: AW=%0d W=%0d AR=%0d", aw_q.size(), w_q.size(), ar_q.size()))
  endfunction

endclass
