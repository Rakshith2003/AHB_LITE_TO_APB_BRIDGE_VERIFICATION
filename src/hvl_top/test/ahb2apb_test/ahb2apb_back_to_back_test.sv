`ifndef AHB2APB_BACK_TO_BACK_TEST_INCLUDED_
`define AHB2APB_BACK_TO_BACK_TEST_INCLUDED_

// Random pipelined back-to-back AHB transfers
class ahb2apb_back_to_back_test extends ahb2apb_base_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_back_to_back_test)

  // Constructor
  function new(string name = "ahb2apb_back_to_back_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Run phase
  task run_phase(uvm_phase phase);

    ahb2apb_virtual_back_to_back_seq seq;

    phase.raise_objection(this);

    seq = ahb2apb_virtual_back_to_back_seq::type_id::create("seq");

    seq.start(ahb2apb_env_h.ahb2apb_virtual_seqr_h);

    phase.drop_objection(this);

  endtask : run_phase

endclass : ahb2apb_back_to_back_test

`endif
