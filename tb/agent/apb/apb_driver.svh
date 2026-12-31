class apb_driver extends uvm_driver #(apb_sequence_item);

  `uvm_component_utils(apb_driver)

  virtual apb_if vif;

  function new(string name = "apb_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (vif == null) `uvm_fatal("apb_driver", "vif is null!")
  endfunction

  virtual task run_phase(uvm_phase phase);
    vif.reset_signals();
    wait (vif.rst_n === 1);
    @(vif.drv_cb);
    forever begin
      seq_item_port.get_next_item(req);
      respond(req);
      seq_item_port.item_done();
    end
  endtask : run_phase

  task respond(apb_sequence_item item);
    do begin
      @(vif.drv_cb);
      if (vif.drv_cb.PSEL !== 1) drive_idle();
    end while (vif.drv_cb.PSEL !== 1);  //setuP 
    vif.drv_cb.PREADY <= 1'b0;
    repeat (item.wait_states) @(vif.drv_cb);
    vif.drv_cb.PRDATA  <= item.rdata;
    vif.drv_cb.PREADY  <= 1'b1;
    vif.drv_cb.PSLVERR <= item.slverr;
    do @(vif.drv_cb); while (!vif.drv_cb.PENABLE);
    vif.drv_cb.PREADY  <= 1'b0;
    vif.drv_cb.PSLVERR <= 1'b0;
  endtask

  task drive_idle();
    vif.drv_cb.PRDATA  <= $urandom();
    vif.drv_cb.PREADY  <= $urandom_range(1);
    vif.drv_cb.PSLVERR <= $urandom_range(1);
  endtask

endclass
