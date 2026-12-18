`ifndef AHB2APB_ENV_PKG_INCLUDED_
`define AHB2APB_ENV_PKG_INCLUDED_

// Environment package
package ahb2apb_env_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;
  import ahb_master_pkg::*;
  import apb_slave_pkg::*;

  // One bit per APB slave (used for per-slave scoreboard settings)
  typedef bit [NO_OF_SLAVES-1:0] slave_mask_t;

  `include "ahb2apb_env_config.sv"
  `include "ahb2apb_virtual_sequencer.sv"
  `include "ahb2apb_scoreboard.sv"
  `include "ahb2apb_subscriber.sv"
  `include "ahb2apb_env.sv"

endpackage : ahb2apb_env_pkg

`endif
