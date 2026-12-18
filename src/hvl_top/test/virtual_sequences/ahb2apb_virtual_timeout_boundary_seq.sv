`ifndef AHB2APB_VIRTUAL_TIMEOUT_BOUNDARY_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_TIMEOUT_BOUNDARY_SEQ_INCLUDED_

// APB wait states just below/at/above the bridge timeout
class ahb2apb_virtual_timeout_boundary_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_timeout_boundary_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_timeout_boundary_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    slave_mask_t timeout_expected = '0;
    slave_mask_t timeout_allowed  = '0;

    // Expected response per slave for the scoreboard:
    //   wait <  timeout : OKAY
    //   wait == timeout : boundary, may or may not time out (allowed)
    //   wait >  timeout : must time out (expected)
    for (int k = 0; k < 6; k++) begin
      if      (slave_wait(k) >  BRIDGE_TIMEOUT_CYCLES) timeout_expected[k] = 1'b1;
      else if (slave_wait(k) == BRIDGE_TIMEOUT_CYCLES) timeout_allowed[k]  = 1'b1;
    end
    p_sequencer.ahb2apb_env_cfg_h.apb_timeout_expected = timeout_expected;
    p_sequencer.ahb2apb_env_cfg_h.apb_timeout_allowed  = timeout_allowed;

    for (int k = 0; k < 6; k++) begin
      slave_wait_min[k] = slave_wait(k);
      slave_wait_max[k] = slave_wait(k);
    end
    for (int d = 0; d < 2; d++) begin
      for (int k = 0; k < 6; k++) begin
        void'(add_tx(slave_addr(k, 'h40 + 4*d), HSIZE_WORD, (d == 0) ? WRITE : READ));
      end
    end
  endfunction : build_scenario

  // Wait states used by slave[k] : timeout-3 .. timeout+2
  virtual function int unsigned slave_wait(int k);
    return BRIDGE_TIMEOUT_CYCLES - 3 + k;
  endfunction : slave_wait

endclass : ahb2apb_virtual_timeout_boundary_seq

`endif
