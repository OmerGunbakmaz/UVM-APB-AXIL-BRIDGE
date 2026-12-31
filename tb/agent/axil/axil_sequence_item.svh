class axil_sequence_item extends uvm_sequence_item;

  `uvm_object_utils(axil_sequence_item)

  function new(string name = "axil_sequence_item");
    super.new(name);
  endfunction

  rand bit write;
  rand bit [31 : 0] addr;
  rand bit [2:0] prot;

  rand bit [31 : 0] wdata;
  rand bit [3:0] wstrb;
  rand int unsigned addr_delay,w_delay,resp_delay;

  logic [31 : 0] rdata;
  logic [1:0] resp;

  bit done;

  int unsigned aw_wait, w_wait;
  int unsigned resp_wait;
  bit overlap;

  constraint c_delay {
    addr_delay dist {0 := 5, [1:5] := 1};
    w_delay    dist {0 := 5, [1:5] := 1};
    resp_delay dist {0 := 5, [1:5] := 1};
  }

  constraint c_addr {
    addr dist {
      [32'h0000_0000 : 32'h0000_1FFF] :/ 90,
      [32'h0000_2000 : 32'h0000_2FFF] :/ 5,
      [32'h0000_3000 : 32'hFFFF_FFFF] :/ 5
    };
  }


  constraint c_strb { soft wstrb != 0; }

  virtual function string convert2string();
    if (write)
      return $sformatf("WR ADDR=0x%08h PROT=%03b WDATA=0x%08h WSTRB=%04b RESP=%02b", addr, prot, wdata, wstrb, resp);
    else return $sformatf("RD ADDR=0x%08h PROT=%03b RDATA=0x%08h RESP=%02b", addr, prot, rdata, resp);
  endfunction

endclass
