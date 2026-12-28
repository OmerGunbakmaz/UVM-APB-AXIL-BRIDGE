interface apb_if (
    input logic clk,
    input logic rst_n
);

  logic [31:0] PADDR;
  logic [31:0] PWDATA;
  logic        PWRITE;
  logic        PSEL;
  logic        PENABLE;
  logic [31:0] PRDATA;
  logic [ 3:0] PSTRB;
  logic [ 2:0] PPROT;
  logic        PREADY;
  logic        PSLVERR;


  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    input PADDR, PWDATA, PWRITE, PSEL, PENABLE, PPROT, PSTRB;
    output PRDATA, PREADY, PSLVERR;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input PADDR, PWDATA, PWRITE, PSEL, PENABLE, PRDATA, PREADY, PSLVERR, PSTRB, PPROT;
  endclocking

  modport drv_mp(clocking drv_cb, input clk, rst_n);
  modport mon_mp(clocking mon_cb, input clk, rst_n);

  //added: start values of the signals driven by the slave
  task reset_signals();
    PREADY  <= 1'b0;
    PRDATA  <= '0;
    PSLVERR <= 1'b0;
  endtask

  //Properties
  property p_setup_to_access;
    @(posedge clk) disable iff (!rst_n) (PSEL && !PENABLE) |=> PENABLE;
  endproperty

  property p_paddr_stable;
    @(posedge clk) disable iff (!rst_n) (PSEL && PENABLE) |-> $stable(
        {PADDR, PPROT, PSTRB}
    );
  endproperty

  property p_pwdata_stable;
    @(posedge clk) disable iff (!rst_n) (PSEL && PENABLE && PWRITE) |-> $stable(
        PWDATA
    );
  endproperty

  property p_pwrite_stable;
    @(posedge clk) disable iff (!rst_n) (PSEL && PENABLE) |-> $stable(
        PWRITE
    );
  endproperty

  property p_no_abort;
    @(posedge clk) disable iff (!rst_n) (PSEL && !(PENABLE && PREADY)) |=> PSEL;
  endproperty

  // X checks
  property p_ctrl_known;
    @(posedge clk) disable iff (!rst_n) !$isunknown(
        {PSEL, PENABLE}
    );
  endproperty

  property p_addr_known;
    @(posedge clk) disable iff (!rst_n) PSEL |-> !$isunknown(
        {PADDR, PWRITE, PPROT, PSTRB}
    );
  endproperty

  property p_pwdata_known;
    @(posedge clk) disable iff (!rst_n) (PSEL && PWRITE) |-> !$isunknown(
        PWDATA
    );
  endproperty

  property p_prdata_known;
    @(posedge clk) disable iff (!rst_n) (PSEL && PENABLE && PREADY && !PWRITE) |-> !$isunknown(
        PRDATA
    );
  endproperty

  property p_pready_known;
    @(posedge clk) disable iff (!rst_n) (PSEL && PENABLE) |-> !$isunknown(
        {PREADY, PSLVERR}
    );
  endproperty

  // Assertions
  a_setup_to_access :
  assert property (p_setup_to_access)
  else $error("APB: SETUP phase not followed by ACCESS phase");
  a_paddr_stable :
  assert property (p_paddr_stable)
  else $error("APB: PADDR/PPROT/PSTRB changed during ACCESS phase");
  a_pwdata_stable :
  assert property (p_pwdata_stable)
  else $error("APB: PWDATA changed during write ACCESS phase");
  a_pwrite_stable :
  assert property (p_pwrite_stable)
  else $error("APB: PWRITE changed during ACCESS phase");
  a_no_abort :
  assert property (p_no_abort)
  else $error("APB: PSEL dropped before PREADY (transfer abandoned)");
  a_ctrl_known :
  assert property (p_ctrl_known)
  else $error("APB: PSEL/PENABLE is X/Z");
  a_addr_known :
  assert property (p_addr_known)
  else $error("APB: PADDR/PWRITE/PPROT/PSTRB is X/Z while PSEL is high");
  a_pwdata_known :
  assert property (p_pwdata_known)
  else $error("APB: PWDATA is X/Z during write");
  a_prdata_known :
  assert property (p_prdata_known)
  else $error("APB: PRDATA is X/Z when read data is taken");
  a_pready_known :
  assert property (p_pready_known)
  else $error("APB: PREADY/PSLVERR is X/Z during ACCESS phase");

endinterface : apb_if
