package apb_agent_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "apb_sequence_item.svh"
  typedef uvm_sequencer#(apb_sequence_item) apb_sequencer;

  `include "apb_agent_config.svh"
  `include "apb_driver.svh"
  `include "apb_monitor.svh"
  `include "apb_agent.svh"
  `include "apb_slave_sequence.svh"

endpackage
