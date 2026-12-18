`ifndef APB_PROTOCOL_CHECKER_INCLUDED_
`define APB_PROTOCOL_CHECKER_INCLUDED_

// APB4 protocol assertions on the bridge APB outputs
module apb_protocol_checker #(
  parameter int N_SLAVES   = 8,
  parameter int ADDR_WIDTH = 32,
  parameter int DATA_WIDTH = 32,
  parameter bit [ADDR_WIDTH-1:0] SLAVE_BASE  = '0,
  parameter bit [ADDR_WIDTH-1:0] SLAVE_RANGE = 32'h1000
)(
  input logic                      pclk,
  input logic                      preset_n,
  input logic [N_SLAVES-1:0]       psel,
  input logic                      penable,
  input logic [ADDR_WIDTH-1:0]     paddr,
  input logic                      pwrite,
  input logic [DATA_WIDTH-1:0]     pwdata,
  input logic [(DATA_WIDTH/8)-1:0] pstrb,
  input logic [2:0]                pprot,
  input logic                      pready
);

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  wire sel        = |psel;
  wire setup_ph   = sel && !penable;
  wire access_ph  = sel &&  penable;

  function automatic int unsigned slave_of(logic [ADDR_WIDTH-1:0] a);
    if (a < SLAVE_BASE || ((a - SLAVE_BASE) / SLAVE_RANGE) >= N_SLAVES) return N_SLAVES;
    return (a - SLAVE_BASE) / SLAVE_RANGE;
  endfunction

  default clocking cb @(posedge pclk); endclocking
  default disable iff (preset_n !== 1'b1);

  A_PSEL_ONEHOT0 : assert property ($onehot0(psel))
    else `uvm_error("APB_SVA", $sformatf("PSEL not one-hot : %b", psel))

  A_PENABLE_NEEDS_PSEL : assert property (penable |-> sel)
    else `uvm_error("APB_SVA", "PENABLE high with no PSEL")

  A_PSEL_MATCHES_PADDR : assert property (sel |-> (slave_of(paddr) < N_SLAVES) && psel == (N_SLAVES'(1) << slave_of(paddr)))
    else `uvm_error("APB_SVA", $sformatf("PSEL=%b does not select the slave of PADDR=0x%0h", psel, paddr))

  A_SETUP_THEN_ACCESS : assert property (setup_ph |=> (penable && psel == $past(psel)))
    else `uvm_error("APB_SVA", "SETUP phase not followed by ACCESS phase of the same slave")

  A_STABLE_SETUP_TO_ACCESS : assert property (setup_ph |=> ($stable(paddr) && $stable(pwrite) && $stable(pprot) &&
                                                            $stable(pstrb) && (!pwrite || $stable(pwdata))))
    else `uvm_error("APB_SVA", "PADDR/PWRITE/PPROT/PSTRB/PWDATA changed between SETUP and ACCESS")

  A_STABLE_IN_ACCESS : assert property ((access_ph && !pready) |=> (!sel || ($stable(psel) && penable && $stable(paddr) &&
                                                                   $stable(pwrite) && $stable(pprot) && $stable(pstrb) &&
                                                                   (!pwrite || $stable(pwdata)))))
    else `uvm_error("APB_SVA", "PSEL/PENABLE/PADDR/PWRITE/PPROT/PSTRB/PWDATA changed during an ACCESS wait state")

  A_PENABLE_LOW_AFTER_READY : assert property ((access_ph && pready) |=> !penable)
    else `uvm_error("APB_SVA", "PENABLE still high after the cycle where PREADY was sampled")

  A_NO_ABANDONED_ACCESS : assert property ((access_ph && !pready) |=> sel)
    else `uvm_warning("APB_SVA", $sformatf("APB access to PADDR=0x%0h abandoned without PREADY (bridge timeout abort)", $past(paddr)))

  C_WAIT_STATE   : cover property (access_ph && !pready);
  C_BACK_TO_BACK : cover property ((access_ph && pready) ##1 setup_ph);

endmodule : apb_protocol_checker

`endif
