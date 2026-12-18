`ifndef AHB_MASTER_SEQ_PKG_INCLUDED_
`define AHB_MASTER_SEQ_PKG_INCLUDED_

// AHB master sequence package
package ahb_master_seq_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;
  import ahb_master_pkg::*;

  `include "ahb_master_base_seq.sv"
  `include "ahb_master_byte_write_seq.sv"
  `include "ahb_master_byte_read_seq.sv"
  `include "ahb_master_halfword_write_seq.sv"
  `include "ahb_master_halfword_read_seq.sv"
  `include "ahb_master_word_write_seq.sv"
  `include "ahb_master_word_read_seq.sv"
  `include "ahb_master_single_seq.sv"
  `include "ahb_master_b2b_seq.sv"
  `include "ahb_master_list_seq.sv"

endpackage : ahb_master_seq_pkg

`endif
