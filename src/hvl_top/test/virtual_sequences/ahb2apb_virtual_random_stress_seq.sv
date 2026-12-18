`ifndef AHB2APB_VIRTUAL_RANDOM_STRESS_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_RANDOM_STRESS_SEQ_INCLUDED_

// Long random mixed-traffic stress
// Plusargs : +B2B_PCT=<n> +ERR_PCT=<n> +UNMAPPED_PCT=<n> +NUM_TX=<n>
class ahb2apb_virtual_random_stress_seq extends ahb2apb_virtual_b2b_seq;
  `uvm_object_utils(ahb2apb_virtual_random_stress_seq)

  // Number of transfers from +NUM_TX (0 = random 150..250)
  int unsigned n_tx = 0;

  constraint num_tx_c { if (n_tx != 0) num_tx == n_tx; else num_tx inside {[150:250]}; }

  // Constructor
  function new(string name = "ahb2apb_virtual_random_stress_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    pipelined    = 1;
    b2b_pct      = 30;
    pslverr_pct  = 10;
    unmapped_pct = 5;
    max_wait     = 5;
    void'($value$plusargs("B2B_PCT=%d",      b2b_pct));
    void'($value$plusargs("ERR_PCT=%d",      pslverr_pct));
    void'($value$plusargs("UNMAPPED_PCT=%d", unmapped_pct));
    void'($value$plusargs("NUM_TX=%d",       n_tx));
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_random_stress_seq")
    end
    `uvm_info(get_type_name(), $sformatf("Random stress : %0d transfers, B2B_PCT=%0d ERR_PCT=%0d UNMAPPED_PCT=%0d",
                                         num_tx, b2b_pct, pslverr_pct, unmapped_pct), UVM_LOW)
    super.body();
  endtask : body

endclass : ahb2apb_virtual_random_stress_seq

`endif
