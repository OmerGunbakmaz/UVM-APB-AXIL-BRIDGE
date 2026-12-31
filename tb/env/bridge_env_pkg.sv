package bridge_env_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import bridge_cfg_pkg::*;
  import axil_agent_pkg::*;
  import apb_agent_pkg::*;

  `include "bridge_env_config.svh"
  `include "bridge_scoreboard.svh"
  `include "axil_coverage.svh"
  `include "apb_coverage.svh"
  `include "bridge_env.svh"

endpackage
