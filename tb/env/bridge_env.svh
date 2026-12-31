class bridge_env extends uvm_env;

  `uvm_component_utils(bridge_env)

  bridge_env_config env_cfg;

  axil_agent        agent_axil;
  apb_agent         agent_apb[NUM_SLAVES];
  bridge_scoreboard scoreboard;
  axil_coverage     axil_cov;
  apb_coverage      apb_cov;

  function new(string name = "bridge_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(bridge_env_config)::get(this, "", "env_cfg", env_cfg))
      `uvm_fatal("bridge_env", "env_cfg has not been set")

    uvm_config_db#(axil_agent_config)::set(this, "agent_axil", "axil_config", env_cfg.axil_cfg);
    agent_axil = axil_agent::type_id::create("agent_axil", this);

    foreach (agent_apb[i]) begin
      string name = $sformatf("agent_apb%0d", i);
      uvm_config_db#(apb_agent_config)::set(this, name, "apb_config", env_cfg.apb_cfg[i]);
      agent_apb[i] = apb_agent::type_id::create(name, this);
    end

    if (env_cfg.has_scoreboard) scoreboard = bridge_scoreboard::type_id::create("scoreboard", this);

    if (env_cfg.has_coverage) begin
      axil_cov = axil_coverage::type_id::create("axil_cov", this);
      apb_cov  = apb_coverage::type_id::create("apb_cov", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (env_cfg.has_scoreboard) begin
      agent_axil.agent_ap.connect(scoreboard.axil_imp);
      foreach (agent_apb[i]) agent_apb[i].agent_ap.connect(scoreboard.apb_imp);
    end

    if (env_cfg.has_coverage) begin
      agent_axil.agent_ap.connect(axil_cov.analysis_export);
      foreach (agent_apb[i]) agent_apb[i].agent_ap.connect(apb_cov.analysis_export);
    end
  endfunction

endclass
