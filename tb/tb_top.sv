module tb_top;

  import uvm_pkg::*;
  import bridge_cfg_pkg::*;
  import bridge_test_pkg::*;

  logic clk = 0;
  logic rst_n = 0;

  always #5 clk = ~clk;

  initial begin
    repeat (5) @(posedge clk);
    rst_n <= 1'b1;
  end

  axil_if axil (
      clk,
      rst_n
  );
  apb_if apb0 (
      clk,
      rst_n
  );
  apb_if apb1 (
      clk,
      rst_n
  );

  AXI_LITE #(
      .AXI_ADDR_WIDTH(32),
      .AXI_DATA_WIDTH(32)
  ) dut_axi ();

  assign dut_axi.aw_addr = axil.awaddr;
  assign dut_axi.aw_prot = axil.awprot;
  assign dut_axi.aw_valid = axil.awvalid;
  assign dut_axi.w_data = axil.wdata;
  assign dut_axi.w_strb = axil.wstrb;
  assign dut_axi.w_valid = axil.wvalid;
  assign dut_axi.b_ready = axil.bready;
  assign dut_axi.ar_addr = axil.araddr;
  assign dut_axi.ar_prot = axil.arprot;
  assign dut_axi.ar_valid = axil.arvalid;
  assign dut_axi.r_ready = axil.rready;

  assign axil.awready = dut_axi.aw_ready;
  assign axil.wready = dut_axi.w_ready;
  assign axil.bresp = dut_axi.b_resp;
  assign axil.bvalid = dut_axi.b_valid;
  assign axil.arready = dut_axi.ar_ready;
  assign axil.rdata = dut_axi.r_data;
  assign axil.rresp = dut_axi.r_resp;
  assign axil.rvalid = dut_axi.r_valid;

  logic [          31:0] paddr;
  logic [           2:0] pprot;
  logic [NUM_SLAVES-1:0] psel;
  logic                  penable;
  logic                  pwrite;
  logic [          31:0] pwdata;
  logic [           3:0] pstrb;

  assign apb0.PSEL = psel[0];
`ifdef BUG_PADDR
  assign apb0.PADDR = (penable && !apb0.PREADY) ? paddr ^ 32'h4 : paddr;
`else
  assign apb0.PADDR = paddr;
`endif
  assign apb0.PPROT   = pprot;
  assign apb0.PENABLE = penable;
  assign apb0.PWRITE  = pwrite;
  assign apb0.PWDATA  = pwdata;
  assign apb0.PSTRB   = pstrb;

  assign apb1.PSEL    = psel[1];
`ifdef BUG_PADDR
  assign apb1.PADDR = (penable && !apb1.PREADY) ? paddr ^ 32'h4 : paddr;
`else
  assign apb1.PADDR = paddr;
`endif
  assign apb1.PPROT   = pprot;
  assign apb1.PENABLE = penable;
  assign apb1.PWRITE  = pwrite;
  assign apb1.PWDATA  = pwdata;
  assign apb1.PSTRB   = pstrb;

  axi_lite_to_apb_intf #(
      .NoApbSlaves(NUM_SLAVES),
      .NoRules    (NUM_RULES),
      .AddrWidth  (32),
      .DataWidth  (32),
      .rule_t     (rule_t)
  ) dut (
      .clk_i     (clk),
      .rst_ni    (rst_n),
      .slv       (dut_axi),
      .paddr_o   (paddr),
      .pprot_o   (pprot),
      .pselx_o   (psel),
      .penable_o (penable),
      .pwrite_o  (pwrite),
      .pwdata_o  (pwdata),
      .pstrb_o   (pstrb),
      .pready_i  ({apb1.PREADY, apb0.PREADY}),
`ifdef BUG_PRDATA
      .prdata_i  ({apb0.PRDATA, apb0.PRDATA}),
`else
      .prdata_i  ({apb1.PRDATA, apb0.PRDATA}),
`endif
`ifdef BUG_PSLVERR
      .pslverr_i (2'b00),
`else
      .pslverr_i ({apb1.PSLVERR, apb0.PSLVERR}),
`endif
      .addr_map_i(ADDR_MAP)
  );

  assert property (@(posedge clk) disable iff (!rst_n) $onehot0(psel))
  else $error("APB: more than one PSEL is high");

  a_penable_needs_sel :
  assert property (@(posedge clk) disable iff (!rst_n) penable |-> |psel)
  else $error("APB: PENABLE is high but no PSEL is high");

  initial begin
    uvm_config_db#(virtual axil_if)::set(null, "uvm_test_top", "axil_vif", axil);
    uvm_config_db#(virtual apb_if)::set(null, "uvm_test_top", "apb_vif0", apb0);
    uvm_config_db#(virtual apb_if)::set(null, "uvm_test_top", "apb_vif1", apb1);
    run_test();
  end
endmodule
