class bridge_env_config extends uvm_object;

  `uvm_object_utils(bridge_env_config)

  axil_agent_config axil_cfg;
  apb_agent_config  apb_cfg[NUM_SLAVES];

  bit has_scoreboard = 1;
  bit has_coverage   = 1;

  function new(string name = "bridge_env_config");
    super.new(name);
  endfunction

endclass
