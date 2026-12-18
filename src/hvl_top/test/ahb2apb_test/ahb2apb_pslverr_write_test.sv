`ifndef AHB2APB_PSLVERR_WRITE_TEST_INCLUDED_
`define AHB2APB_PSLVERR_WRITE_TEST_INCLUDED_

// Write where the APB slave returns PSLVERR
class ahb2apb_pslverr_write_test extends ahb2apb_base_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_pslverr_write_test)

  // Constructor
  function new(string name = "ahb2apb_pslverr_write_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Run phase
  task run_phase(uvm_phase phase);

    ahb2apb_virtual_pslverr_write_seq seq;

    phase.raise_objection(this);

    seq = ahb2apb_virtual_pslverr_write_seq::type_id::create("seq");

    seq.start(ahb2apb_env_h.ahb2apb_virtual_seqr_h);

    phase.drop_objection(this);

  endtask : run_phase

endclass : ahb2apb_pslverr_write_test

`endif
