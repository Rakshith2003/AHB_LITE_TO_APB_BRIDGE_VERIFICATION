`ifndef HVL_TOP_INCLUDED_
`define HVL_TOP_INCLUDED_

// HVL top: starts the UVM test
module hvl_top;

  import uvm_pkg::*;
  import ahb2apb_test_pkg::*;

  initial begin
    run_test("ahb2apb_base_test");
  end

endmodule : hvl_top

`endif
