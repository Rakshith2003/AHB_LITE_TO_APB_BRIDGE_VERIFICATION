`ifndef APB_SLAVE_SEQ_PKG_INCLUDED_
`define APB_SLAVE_SEQ_PKG_INCLUDED_

// APB slave sequence package
package apb_slave_seq_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import apb_slave_pkg::*;
  import apb_global_pkg::*;

  `include "apb_slave_base_seq.sv"
  `include "apb_slave_write_seq.sv"
  `include "apb_slave_read_seq.sv"
  `include "apb_slave_resp_seq.sv"

endpackage : apb_slave_seq_pkg

`endif
