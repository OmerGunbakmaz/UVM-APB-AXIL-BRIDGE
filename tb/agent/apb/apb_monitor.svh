class apb_monitor extends uvm_monitor;

  `uvm_component_utils(apb_monitor)
  uvm_analysis_port #(apb_sequence_item) ap;
  virtual apb_if vif;

  int unsigned slave_id;

  // transfer in progress
  bit busy;
  int unsigned waits;

  function new(string name = "apb_monitor", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (vif == null) `uvm_fatal("apb_monitor", "vif is null!")
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    forever begin
      @(vif.mon_cb);
      if (vif.rst_n !== 1'b1) begin
        busy  = 0;
        waits = 0;
        continue;
      end

      if (vif.mon_cb.PSEL !== 1'b1) continue;
      busy = 1;

      //setup 
      if (vif.mon_cb.PENABLE !== 1'b1) continue;

      // access 
      if (vif.mon_cb.PREADY !== 1'b1) begin
        waits++;  //hata cikabilir sonra bak 
        continue;
      end

      // PSEL,PENABLE,PREADY 
      collect_transfer();
      busy  = 0;
      waits = 0;
    end
  endtask

  function void collect_transfer();
    apb_sequence_item item = apb_sequence_item::type_id::create("item");

    item.slave_id    = slave_id;
    item.addr        = vif.mon_cb.PADDR;
    item.write       = vif.mon_cb.PWRITE;
    item.strb        = vif.mon_cb.PSTRB;
    item.prot        = vif.mon_cb.PPROT;
    item.slverr      = vif.mon_cb.PSLVERR;
    item.wait_states = waits;

    if (item.write) item.wdata = vif.mon_cb.PWDATA;
    else item.rdata = vif.mon_cb.PRDATA;

    `uvm_info("apb_monitor", item.convert2string(), UVM_HIGH)
    ap.write(item);
  endfunction

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (busy) `uvm_error("apb_monitor", $sformatf("APB%0d transfer started but never finished", slave_id))
  endfunction

endclass
