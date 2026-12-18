`ifndef AHB2APB_UNSUPPORTED_HSIZE_READ_TEST_INCLUDED_
`define AHB2APB_UNSUPPORTED_HSIZE_READ_TEST_INCLUDED_

// Read with HSIZE wider than the 32-bit bus
class ahb2apb_unsupported_hsize_read_test extends ahb2apb_base_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_unsupported_hsize_read_test)

  // Constructor
  function new(string name = "ahb2apb_unsupported_hsize_read_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Run phase
  task run_phase(uvm_phase phase);

    ahb2apb_virtual_unsupported_hsize_read_seq seq;

    phase.raise_objection(this);

    seq = ahb2apb_virtual_unsupported_hsize_read_seq::type_id::create("seq");

    seq.start(ahb2apb_env_h.ahb2apb_virtual_seqr_h);

    phase.drop_objection(this);

  endtask : run_phase

endclass : ahb2apb_unsupported_hsize_read_test

`endif
