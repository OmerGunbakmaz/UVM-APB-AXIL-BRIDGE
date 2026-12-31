package bridge_test_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import bridge_cfg_pkg::*;
  import axil_agent_pkg::*;
  import apb_agent_pkg::*;
  import bridge_env_pkg::*;
  import bridge_seq_pkg::*;

  `include "axil_base_test.svh"
  `include "axil_smoke_test.svh"
  `include "axil_error_test.svh"
  `include "axil_random_test.svh"

endpackage
