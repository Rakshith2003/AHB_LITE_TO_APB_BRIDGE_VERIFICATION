`ifndef AHB2APB_TEST_PKG_INCLUDED_
`define AHB2APB_TEST_PKG_INCLUDED_

// Test package
package ahb2apb_test_pkg;

  `include "uvm_macros.svh"
  import uvm_pkg::*;

  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;
  import ahb_master_pkg::*;
  import apb_slave_pkg::*;
  import ahb2apb_env_pkg::*;
  import ahb_master_seq_pkg::*;
  import apb_slave_seq_pkg::*;
  import ahb2apb_virtual_seq_pkg::*;

  `include "ahb2apb_base_test.sv"
  `include "ahb2apb_byte_write_test.sv"
  `include "ahb2apb_byte_read_test.sv"
  `include "ahb2apb_halfword_write_test.sv"
  `include "ahb2apb_halfword_read_test.sv"
  `include "ahb2apb_word_write_test.sv"
  `include "ahb2apb_word_read_test.sv"
  `include "ahb2apb_pslverr_write_test.sv"
  `include "ahb2apb_pslverr_read_test.sv"
  `include "ahb2apb_decode_error_write_test.sv"
  `include "ahb2apb_decode_error_read_test.sv"
  `include "ahb2apb_timeout_write_test.sv"
  `include "ahb2apb_timeout_read_test.sv"
  `include "ahb2apb_multi_transfer_test.sv"
  `include "ahb2apb_back_to_back_test.sv"
  `include "ahb2apb_misaligned_write_test.sv"
  `include "ahb2apb_misaligned_read_test.sv"
  `include "ahb2apb_unsupported_hsize_write_test.sv"
  `include "ahb2apb_unsupported_hsize_read_test.sv"
  `include "ahb2apb_error_then_okay_test.sv"
  `include "ahb2apb_timeout_boundary_test.sv"
  `include "ahb2apb_address_boundary_test.sv"
  `include "ahb2apb_no_transfer_test.sv"
  `include "ahb2apb_hreset_mid_transfer_test.sv"
  `include "ahb2apb_preset_mid_transfer_test.sv"
  `include "ahb2apb_preset_mid_second_transfer_test.sv"
  `include "ahb2apb_incr_burst_test.sv"
  `include "ahb2apb_incr_burst_busy_test.sv"
  `include "ahb2apb_back_to_back_error_test.sv"
  `include "ahb2apb_write_read_memory_test.sv"
  `include "ahb2apb_random_stress_test.sv"

endpackage : ahb2apb_test_pkg

`endif
