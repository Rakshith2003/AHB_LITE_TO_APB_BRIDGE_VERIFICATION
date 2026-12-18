`ifndef AHB2APB_WRITE_READ_MEMORY_TEST_INCLUDED_
`define AHB2APB_WRITE_READ_MEMORY_TEST_INCLUDED_

// Write then read back through slave memory (data integrity)
class ahb2apb_write_read_memory_test extends ahb2apb_base_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_write_read_memory_test)

  // Constructor
  function new(string name = "ahb2apb_write_read_memory_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Run phase
  task run_phase(uvm_phase phase);

    ahb2apb_virtual_write_read_memory_seq seq;

    phase.raise_objection(this);

    seq = ahb2apb_virtual_write_read_memory_seq::type_id::create("seq");

    seq.start(ahb2apb_env_h.ahb2apb_virtual_seqr_h);

    phase.drop_objection(this);

  endtask : run_phase

endclass : ahb2apb_write_read_memory_test

`endif
