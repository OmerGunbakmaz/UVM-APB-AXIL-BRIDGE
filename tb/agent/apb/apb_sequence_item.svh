class apb_sequence_item extends uvm_sequence_item;

  `uvm_object_utils(apb_sequence_item)

  logic [31:0]  addr;
  logic [31:0]  wdata;
  logic         write;
  logic [3:0]   strb;
  logic [2:0]   prot;

  rand bit [31:0]   rdata;
  rand bit          slverr;
  rand int unsigned wait_states;

  int unsigned slave_id;

  constraint c_wait {
    wait_states dist {0 := 5, [1:5] := 1};
  }

  constraint c_slverr {
    slverr dist {0 := 9, 1 := 1};
  }

  function new(string name = "apb_sequence_item");
    super.new(name);
  endfunction

  function string convert2string();
    if (write)
      return $sformatf(
          "APB%0d WR addr=0x%08h wdata=0x%08h strb=%04b prot=%03b slverr=%0b wait=%0d",
          slave_id,
          addr,
          wdata,
          strb,
          prot,
          slverr,
          wait_states
      );
    else
      return $sformatf(
          "APB%0d RD addr=0x%08h rdata=0x%08h strb=%04b prot=%03b slverr=%0b wait=%0d",
          slave_id,
          addr,
          rdata,
          strb,
          prot,
          slverr,
          wait_states
      );
  endfunction

endclass
