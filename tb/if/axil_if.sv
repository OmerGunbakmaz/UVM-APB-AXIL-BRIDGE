interface axil_if (
    input clk,
    input rst_n
);
  //aw
  logic [31:0] awaddr;
  logic [ 2:0] awprot;
  logic        awvalid;
  logic        awready;
  //w
  logic [31:0] wdata;
  logic [ 3:0] wstrb;
  logic        wvalid;
  logic        wready;

  //b
  logic [ 1:0] bresp;
  logic        bvalid;
  logic        bready;


  //ar
  logic [31:0] araddr;
  logic [ 2:0] arprot;
  logic        arvalid;
  logic        arready;
  //r
  logic [31:0] rdata;
  logic [ 1:0] rresp;
  logic        rvalid;
  logic        rready;


  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    //aw
    output awaddr, awprot, awvalid;
    input awready;
    //w
    output wdata, wstrb, wvalid;
    input wready;
    //b
    output bready;
    input bresp, bvalid;
    //ar
    output araddr, arprot, arvalid;
    input arready;
    //r
    output rready;
    input rdata, rresp, rvalid;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    //aw
    input awaddr, awprot, awvalid;
    input awready;
    //w
    input wdata, wstrb, wvalid;
    input wready;
    //b
    input bready;
    input bresp, bvalid;
    //ar
    input araddr, arprot, arvalid;
    input arready;
    //r
    input rready;
    input rdata, rresp, rvalid;
  endclocking

  task reset_signals();
    awvalid <= 1'b0;
    wvalid  <= 1'b0;
    bready  <= 1'b0;
    arvalid <= 1'b0;
    rready  <= 1'b0;
  endtask

  //aw
  property p_awvalid_held;
    @(posedge clk) disable iff (!rst_n) (awvalid && !awready) |=> awvalid;
  endproperty
  property p_aw_stable;
    @(posedge clk) disable iff (!rst_n) (awvalid && !awready) |=> $stable(
        {awaddr, awprot}
    );
  endproperty

  //w
  property p_wvalid_held;
    @(posedge clk) disable iff (!rst_n) (wvalid && !wready) |=> wvalid;
  endproperty
  property p_w_stable;
    @(posedge clk) disable iff (!rst_n) (wvalid && !wready) |=> $stable(
        {wdata, wstrb}
    );
  endproperty

  //b
  property p_bvalid_held;
    @(posedge clk) disable iff (!rst_n) (bvalid && !bready) |=> bvalid;
  endproperty
  property p_b_stable;
    @(posedge clk) disable iff (!rst_n) (bvalid && !bready) |=> $stable(
        {bresp}
    );
  endproperty

  //ar
  property p_arvalid_held;
    @(posedge clk) disable iff (!rst_n) (arvalid && !arready) |=> arvalid;
  endproperty
  property p_ar_stable;
    @(posedge clk) disable iff (!rst_n) (arvalid && !arready) |=> $stable(
        {araddr, arprot}
    );
  endproperty

  //r
  property p_rvalid_held;
    @(posedge clk) disable iff (!rst_n) (rvalid && !rready) |=> rvalid;
  endproperty
  property p_r_stable;
    @(posedge clk) disable iff (!rst_n) (rvalid && !rready) |=> $stable(
        {rdata, rresp}
    );
  endproperty

  // X check
  property p_ctrl_known;
    @(posedge clk) disable iff (!rst_n) !$isunknown(
        {awvalid, awready, wvalid, wready, bvalid, bready, arvalid, arready, rvalid, rready}
    );
  endproperty

  //assertions
  a_awvalid_held :
  assert property (p_awvalid_held)
  else $error("AXIL: AWVALID dropped before AWREADY");
  a_aw_stable :
  assert property (p_aw_stable)
  else $error("AXIL: AW payload changed before AWREADY");
  a_wvalid_held :
  assert property (p_wvalid_held)
  else $error("AXIL: WVALID dropped before WREADY");
  a_w_stable :
  assert property (p_w_stable)
  else $error("AXIL: W payload changed before WREADY");
  a_bvalid_held :
  assert property (p_bvalid_held)
  else $error("AXIL: BVALID dropped before BREADY");
  a_b_stable :
  assert property (p_b_stable)
  else $error("AXIL: B payload changed before BREADY");
  a_arvalid_held :
  assert property (p_arvalid_held)
  else $error("AXIL: ARVALID dropped before ARREADY");
  a_ar_stable :
  assert property (p_ar_stable)
  else $error("AXIL: AR payload changed before ARREADY");
  a_rvalid_held :
  assert property (p_rvalid_held)
  else $error("AXIL: RVALID dropped before RREADY");
  a_r_stable :
  assert property (p_r_stable)
  else $error("AXIL: R payload changed before RREADY");
  a_ctrl_known :
  assert property (p_ctrl_known)
  else $error("AXIL: a VALID/READY signal is X/Z");

endinterface
