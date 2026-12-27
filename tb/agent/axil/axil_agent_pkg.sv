package axil_agent_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "axil_sequence_item.svh"
  typedef uvm_sequencer#(axil_sequence_item) axil_sequencer;

  `include "axil_agent_config.svh"
  `include "axil_driver.svh"
  `include "axil_monitor.svh"
  `include "axil_agent.svh"

endpackage
