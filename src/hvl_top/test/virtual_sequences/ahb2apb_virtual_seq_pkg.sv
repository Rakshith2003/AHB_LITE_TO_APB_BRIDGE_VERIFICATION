`ifndef AHB2APB_VIRTUAL_SEQ_PKG_INCLUDED_
`define AHB2APB_VIRTUAL_SEQ_PKG_INCLUDED_

// Virtual sequence package
package ahb2apb_virtual_seq_pkg;

   `include "uvm_macros.svh"
  import uvm_pkg::*;
  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;
  import ahb2apb_env_pkg::*;
  import ahb_master_pkg::*;
  import apb_slave_pkg::*;
  import ahb_master_seq_pkg::*;
  import apb_slave_seq_pkg::*;

  `include "ahb2apb_virtual_base_seq.sv"
  `include "ahb2apb_virtual_byte_write_seq.sv"
  `include "ahb2apb_virtual_byte_read_seq.sv"
  `include "ahb2apb_virtual_halfword_write_seq.sv"
  `include "ahb2apb_virtual_halfword_read_seq.sv"
  `include "ahb2apb_virtual_word_write_seq.sv"
  `include "ahb2apb_virtual_word_read_seq.sv"
  `include "ahb2apb_virtual_single_seq.sv"
  `include "ahb2apb_virtual_b2b_seq.sv"
  `include "ahb2apb_virtual_list_seq.sv"

  // Scenario sequences (one per test)
  `include "ahb2apb_virtual_address_boundary_seq.sv"
  `include "ahb2apb_virtual_back_to_back_seq.sv"
  `include "ahb2apb_virtual_back_to_back_error_seq.sv"
  `include "ahb2apb_virtual_decode_error_read_seq.sv"
  `include "ahb2apb_virtual_decode_error_write_seq.sv"
  `include "ahb2apb_virtual_error_then_okay_seq.sv"
  `include "ahb2apb_virtual_incr_burst_seq.sv"
  `include "ahb2apb_virtual_incr_burst_busy_seq.sv"
  `include "ahb2apb_virtual_misaligned_read_seq.sv"
  `include "ahb2apb_virtual_misaligned_write_seq.sv"
  `include "ahb2apb_virtual_multi_transfer_seq.sv"
  `include "ahb2apb_virtual_no_transfer_seq.sv"
  `include "ahb2apb_virtual_pslverr_read_seq.sv"
  `include "ahb2apb_virtual_pslverr_write_seq.sv"
  `include "ahb2apb_virtual_random_stress_seq.sv"
  `include "ahb2apb_virtual_timeout_boundary_seq.sv"
  `include "ahb2apb_virtual_timeout_read_seq.sv"
  `include "ahb2apb_virtual_timeout_write_seq.sv"
  `include "ahb2apb_virtual_unsupported_hsize_read_seq.sv"
  `include "ahb2apb_virtual_unsupported_hsize_write_seq.sv"
  `include "ahb2apb_virtual_write_read_memory_seq.sv"
  `include "ahb2apb_virtual_reset_base_seq.sv"
  `include "ahb2apb_virtual_hreset_mid_transfer_seq.sv"
  `include "ahb2apb_virtual_preset_mid_transfer_seq.sv"
  `include "ahb2apb_virtual_preset_mid_second_transfer_seq.sv"

endpackage : ahb2apb_virtual_seq_pkg

`endif
