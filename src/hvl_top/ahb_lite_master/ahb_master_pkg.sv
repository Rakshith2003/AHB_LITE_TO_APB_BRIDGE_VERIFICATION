`ifndef AHB_MASTER_PKG_INCLUDED_
`define AHB_MASTER_PKG_INCLUDED_

// AHB-Lite master agent package
package ahb_master_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;

  `include "ahb_master_tx.sv"
  `include "ahb_master_agent_config.sv"
  `include "ahb_master_sequencer.sv"
  `include "ahb_master_driver.sv"
  `include "ahb_master_monitor.sv"
  `include "ahb_master_agent.sv"

endpackage : ahb_master_pkg

`endif
