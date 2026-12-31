package bridge_cfg_pkg;

  localparam int unsigned NUM_SLAVES = 2;
  localparam int unsigned NUM_RULES  = 2;

  typedef axi_pkg::xbar_rule_32_t rule_t;

  localparam rule_t [NUM_RULES-1:0] ADDR_MAP = '{
      '{idx: 1, start_addr: 32'h0000_1000, end_addr: 32'h0000_2000},
      '{idx: 0, start_addr: 32'h0000_0000, end_addr: 32'h0000_1000}
  };

  localparam int UNMAPPED = -1;

  function automatic int get_slave(bit [31:0] addr);
    foreach (ADDR_MAP[i]) if (addr >= ADDR_MAP[i].start_addr && addr < ADDR_MAP[i].end_addr) return ADDR_MAP[i].idx;
    return UNMAPPED;
  endfunction

endpackage
