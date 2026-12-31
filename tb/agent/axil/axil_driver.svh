class axil_driver extends uvm_driver #(axil_sequence_item);

  `uvm_component_utils(axil_driver)

  virtual axil_if vif;
  mailbox #(axil_sequence_item) wr_mbx, rd_mbx;

  function new(string name = "axil_driver", uvm_component parent);
    super.new(name, parent);
    //boundless mailbox wouldve made a mess cause afterr the testends there mightve still been items to drive 
    wr_mbx = new(4);
    rd_mbx = new(4);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (vif == null) `uvm_fatal("axil_driver", "vif is null!")
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    vif.reset_signals();
    wait (vif.rst_n === 1'b1);
    @(vif.drv_cb);
    fork
      get_items();
      drive_writes();
      drive_reads();
    join
  endtask

  task get_items();
    forever begin
      axil_sequence_item item;
      seq_item_port.get(item);
      `uvm_info("axil_driver", item.convert2string(), UVM_HIGH)
      if (item.write) wr_mbx.put(item);
      else rd_mbx.put(item);
    end
  endtask

  //write and resp
  task drive_writes();
    forever begin
      axil_sequence_item item;
      wr_mbx.get(item);
      fork
        drive_aw(item);
        drive_w(item);
      join
      get_b(item);
      item.done = 1'b1;
    end
  endtask

  task drive_aw(axil_sequence_item item);
    repeat (item.addr_delay) @(vif.drv_cb);
    vif.drv_cb.awaddr  <= item.addr;
    vif.drv_cb.awprot  <= item.prot;
    vif.drv_cb.awvalid <= 1'b1;
    do @(vif.drv_cb); while (vif.drv_cb.awready !== 1'b1);
    vif.drv_cb.awvalid <= 1'b0;
  endtask

  task drive_w(axil_sequence_item item);
    repeat (item.w_delay) @(vif.drv_cb);
    vif.drv_cb.wdata  <= item.wdata;
    vif.drv_cb.wstrb  <= item.wstrb;
    vif.drv_cb.wvalid <= 1'b1;
    do @(vif.drv_cb); while (vif.drv_cb.wready !== 1'b1);
    vif.drv_cb.wvalid <= 1'b0;
  endtask

  task get_b(axil_sequence_item item);
    repeat (item.resp_delay) @(vif.drv_cb);
    vif.drv_cb.bready <= 1'b1;
    do @(vif.drv_cb); while (vif.drv_cb.bvalid !== 1'b1);
    item.resp = vif.drv_cb.bresp;
    vif.drv_cb.bready <= 1'b0;
  endtask

  //read
  task drive_reads();
    forever begin
      axil_sequence_item item;
      rd_mbx.get(item);
      drive_ar(item);
      get_r(item);
      item.done = 1'b1;
    end
  endtask

  task drive_ar(axil_sequence_item item);
    repeat (item.addr_delay) @(vif.drv_cb);
    vif.drv_cb.araddr  <= item.addr;
    vif.drv_cb.arprot  <= item.prot;
    vif.drv_cb.arvalid <= 1'b1;
    do @(vif.drv_cb); while (vif.drv_cb.arready !== 1'b1);
    vif.drv_cb.arvalid <= 1'b0;
  endtask

  task get_r(axil_sequence_item item);
    repeat (item.resp_delay) @(vif.drv_cb);
    vif.drv_cb.rready <= 1'b1;
    do @(vif.drv_cb); while (vif.drv_cb.rvalid !== 1'b1);
    item.rdata = vif.drv_cb.rdata;
    item.resp  = vif.drv_cb.rresp;
    vif.drv_cb.rready <= 1'b0;
  endtask

endclass
