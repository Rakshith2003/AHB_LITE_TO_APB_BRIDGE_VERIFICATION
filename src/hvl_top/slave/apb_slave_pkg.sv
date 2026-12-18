`ifndef APB_SLAVE_PKG_INCLUDED_
`define APB_SLAVE_PKG_INCLUDED_

// APB slave agent package
package apb_slave_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  import apb_global_pkg::*;

  `include "apb_slave_tx.sv"
  `include "apb_slave_agent_config.sv"
  `include "apb_slave_seq_item_converter.sv"
  `include "apb_slave_cfg_converter.sv"
  `include "apb_slave_sequencer.sv"
  `include "apb_slave_driver_proxy.sv"
  `include "apb_slave_monitor_proxy.sv"
  `include "apb_slave_coverage.sv"
  `include "apb_slave_agent.sv"

endpackage : apb_slave_pkg

`endif
