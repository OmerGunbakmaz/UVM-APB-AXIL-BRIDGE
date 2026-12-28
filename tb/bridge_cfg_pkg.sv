// Fixed settings of the bridge, used by tb_top, scoreboard, sequences and coverage
package bridge_cfg_pkg;

  localparam int unsigned NUM_SLAVES = 2;
  localparam int unsigned NUM_RULES  = 2;

  typedef axi_pkg::xbar_rule_32_t rule_t;

  //end_addr is not included in the range
  localparam rule_t [NUM_RULES-1:0] ADDR_MAP = '{
      '{idx: 1, start_addr: 32'h0000_1000, end_addr: 32'h0000_2000},
      '{idx: 0, start_addr: 32'h0000_0000, end_addr: 32'h0000_1000}
  };

endpackage
