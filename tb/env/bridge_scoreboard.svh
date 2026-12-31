`uvm_analysis_imp_decl(_axil)
`uvm_analysis_imp_decl(_apb)

class bridge_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(bridge_scoreboard)

  uvm_analysis_imp_axil #(axil_sequence_item, bridge_scoreboard) axil_imp;
  uvm_analysis_imp_apb #(apb_sequence_item, bridge_scoreboard)   apb_imp;

  axil_sequence_item axil_wr_q[$], axil_rd_q[$];
  apb_sequence_item apb_wr_q[$], apb_rd_q[$];

  int unsigned n_checked;
  int unsigned n_decerr;
  int unsigned n_errors;

  int unsigned n_zero_strb_axil, n_zero_strb_apb;

  function new(string name = "bridge_scoreboard", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    axil_imp = new("axil_imp", this);
    apb_imp  = new("apb_imp", this);
  endfunction

  function void write_axil(axil_sequence_item t);
    if (t.write && t.wstrb == 0) begin
      n_zero_strb_axil++;
      `uvm_info("bridge_scoreboard", {"WSTRB=0, not checked: ", t.convert2string()}, UVM_LOW)
      return;
    end

    if (get_slave(t.addr) == UNMAPPED) begin
      n_decerr++;
      if (t.resp !== axi_pkg::RESP_DECERR) sb_error({"expected DECERR: ", t.convert2string()});
      return;
    end

    if (t.write) axil_wr_q.push_back(t);
    else axil_rd_q.push_back(t);
    compare_queues();
  endfunction

  function void write_apb(apb_sequence_item t);
    if (t.write && t.strb === 0) begin
      n_zero_strb_apb++;
      return;
    end

    if (t.write) apb_wr_q.push_back(t);
    else apb_rd_q.push_back(t);
    compare_queues();
  endfunction

  function void compare_queues();
    while (axil_wr_q.size() != 0 && apb_wr_q.size() != 0) compare(axil_wr_q.pop_front(), apb_wr_q.pop_front());
    while (axil_rd_q.size() != 0 && apb_rd_q.size() != 0) compare(axil_rd_q.pop_front(), apb_rd_q.pop_front());
  endfunction

  function void compare(axil_sequence_item axil, apb_sequence_item apb);
    string diff = "";
    bit [1:0] exp_resp = apb.slverr ? axi_pkg::RESP_SLVERR : axi_pkg::RESP_OKAY;

    n_checked++;

    if (apb.slave_id != get_slave(axil.addr)) diff = {diff, " slave"};
    if (apb.addr !== {axil.addr[31:2], 2'b00}) diff = {diff, " addr"};
    if (apb.prot !== axil.prot) diff = {diff, " prot"};
    if (axil.resp !== exp_resp) diff = {diff, " resp"};

    if (axil.write) begin
      if (apb.wdata !== axil.wdata) diff = {diff, " wdata"};
      if (apb.strb !== axil.wstrb) diff = {diff, " strb"};
    end else begin
      if (axil.rdata !== apb.rdata) diff = {diff, " rdata"};
      if (apb.strb !== 0) diff = {diff, " strb"};
    end

    if (diff != "")
      sb_error($sformatf("mismatch in:%s\n  AXI  %s\n  %s", diff, axil.convert2string(), apb.convert2string()));
    else `uvm_info("bridge_scoreboard", {"ok: ", apb.convert2string()}, UVM_HIGH)
  endfunction

  function void sb_error(string msg);
    n_errors++;
    `uvm_error("bridge_scoreboard", msg)
  endfunction

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (axil_wr_q.size() != 0) sb_error($sformatf("%0d AXI write(s) never seen on APB", axil_wr_q.size()));
    if (axil_rd_q.size() != 0) sb_error($sformatf("%0d AXI read(s) never seen on APB", axil_rd_q.size()));
    if (apb_wr_q.size() != 0) sb_error($sformatf("%0d extra APB write(s)", apb_wr_q.size()));
    if (apb_rd_q.size() != 0) sb_error($sformatf("%0d extra APB read(s)", apb_rd_q.size()));
    if (n_checked == 0) sb_error("nothing was compared");
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("bridge_scoreboard", $sformatf("compared %0d, DECERR %0d, errors %0d", n_checked, n_decerr, n_errors),
              UVM_LOW)
    if (n_zero_strb_axil != 0)
      `uvm_info("bridge_scoreboard", $sformatf(
                "WSTRB=0: %0d AXI write(s), %0d APB transfer(s)", n_zero_strb_axil, n_zero_strb_apb), UVM_LOW)
  endfunction

endclass
