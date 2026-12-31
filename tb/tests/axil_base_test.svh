class axil_base_test extends uvm_test;

  `uvm_component_utils(axil_base_test)

  bridge_env        env;
  bridge_env_config env_cfg;

  function new(string name = "axil_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    virtual axil_if axil_vif;
    virtual apb_if apb_vif;

    super.build_phase(phase);
    env_cfg = bridge_env_config::type_id::create("env_cfg");

    if (!uvm_config_db#(virtual axil_if)::get(this, "", "axil_vif", axil_vif))
      `uvm_fatal("axil_base_test", "axil_vif has not been set")
    env_cfg.axil_cfg = axil_agent_config::type_id::create("axil_cfg");
    env_cfg.axil_cfg.set_vif(axil_vif);

    foreach (env_cfg.apb_cfg[i]) begin
      if (!uvm_config_db#(virtual apb_if)::get(this, "", $sformatf("apb_vif%0d", i), apb_vif))
        `uvm_fatal("axil_base_test", $sformatf("apb_vif%0d has not been set", i))
      env_cfg.apb_cfg[i] = apb_agent_config::type_id::create($sformatf("apb_cfg%0d", i));
      env_cfg.apb_cfg[i].set_vif(apb_vif);
      env_cfg.apb_cfg[i].set_id(i);
    end

    uvm_config_db#(bridge_env_config)::set(this, "env", "env_cfg", env_cfg);
    env = bridge_env::type_id::create("env", this);

    uvm_top.set_timeout(1ms);
  endfunction

  virtual function void setup_slave(apb_slave_sequence seq);
  endfunction

  virtual task run_phase(uvm_phase phase);
    axil_base_seq main_seq;
    super.run_phase(phase);

    foreach (env.agent_apb[i]) begin
      automatic int id = i;
      automatic apb_slave_sequence slave_seq = apb_slave_sequence::type_id::create($sformatf("slave_seq%0d", id));
      setup_slave(slave_seq);
      fork
        slave_seq.start(env.agent_apb[id].sequencer);
      join_none
    end

    main_seq = axil_base_seq::type_id::create("main_seq");
    `uvm_info("axil_base_test", $sformatf("main seq: %s", main_seq.get_type_name()), UVM_LOW)

    phase.raise_objection(this);
    main_seq.start(env.agent_axil.sequencer);
    #100ns;
    phase.drop_objection(this);
  endtask

endclass
