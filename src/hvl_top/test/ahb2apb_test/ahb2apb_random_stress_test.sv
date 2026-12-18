`ifndef AHB2APB_RANDOM_STRESS_TEST_INCLUDED_
`define AHB2APB_RANDOM_STRESS_TEST_INCLUDED_

// Long random mixed-traffic stress test
// Plusargs : +B2B_PCT=<n> +ERR_PCT=<n> +UNMAPPED_PCT=<n> +NUM_TX=<n>
class ahb2apb_random_stress_test extends ahb2apb_base_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_random_stress_test)

  // Constructor
  function new(string name = "ahb2apb_random_stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_top.set_timeout(2ms, 1);
  endfunction : build_phase

  // Run phase
  task run_phase(uvm_phase phase);

    ahb2apb_virtual_random_stress_seq seq;

    phase.raise_objection(this);

    seq = ahb2apb_virtual_random_stress_seq::type_id::create("seq");

    seq.start(ahb2apb_env_h.ahb2apb_virtual_seqr_h);

    phase.drop_objection(this);

  endtask : run_phase

endclass : ahb2apb_random_stress_test

`endif
