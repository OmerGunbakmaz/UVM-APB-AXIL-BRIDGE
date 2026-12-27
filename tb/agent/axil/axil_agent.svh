class axil_agent extends uvm_agent;

  `uvm_component_utils(axil_agent)
  axil_driver driver;
  axil_monitor monitor;
  axil_sequencer sequencer;
  axil_agent_config cfg;
  virtual axil_if vif;
  uvm_analysis_port #(axil_sequence_item) agent_ap;

  function new(string name = "axil_agent", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(axil_agent_config)::get(this, "", "axil_config", cfg))
      `uvm_fatal("axil_agent", "axil_config has not been set")

    is_active = cfg.get_is_active();
    vif = cfg.get_vif();

    monitor = axil_monitor::type_id::create("monitor", this);
    monitor.vif = vif;

    if (is_active == UVM_ACTIVE) begin
      driver = axil_driver::type_id::create("driver", this);
      sequencer = axil_sequencer::type_id::create("sequencer", this);
      driver.vif = vif;
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent_ap = monitor.ap;
    if (is_active == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction

endclass
