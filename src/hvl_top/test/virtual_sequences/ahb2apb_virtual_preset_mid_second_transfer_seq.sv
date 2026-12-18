`ifndef AHB2APB_VIRTUAL_PRESET_MID_SECOND_TRANSFER_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_PRESET_MID_SECOND_TRANSFER_SEQ_INCLUDED_

// PRESETn pulsed during the second transfer's APB access phase
// Item 0 (slave[1]) completes, item 1 (slave[0], 12 wait states) is cut by PRESETn.
class ahb2apb_virtual_preset_mid_second_transfer_seq extends ahb2apb_virtual_preset_mid_transfer_seq;
  `uvm_object_utils(ahb2apb_virtual_preset_mid_second_transfer_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_preset_mid_second_transfer_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    slave_wait_min[0] = 12;
    slave_wait_max[0] = 12;

    void'(add_tx(slave_addr(1, 'h200), HSIZE_WORD, WRITE));
    delay_next(100);
    void'(add_tx(slave_addr(0, 'h100), HSIZE_WORD, READ));
    delay_next(800);
    void'(add_tx(slave_addr(1, 'h100), HSIZE_WORD, WRITE));
    void'(add_tx(slave_addr(1, 'h104), HSIZE_WORD, READ));
    void'(add_tx(slave_addr(2, 'h100), HSIZE_HALFWORD, WRITE));
    void'(add_tx(slave_addr(2, 'h106), HSIZE_HALFWORD, READ));
  endfunction : build_scenario

  // Skip the first APB access, pulse PRESETn in the second one
  virtual task apply_reset();
    p_sequencer.rst_vif.wait_apb_access(0);
    wait (p_sequencer.rst_vif.apb_access === 1'b0);
    p_sequencer.rst_vif.wait_apb_access(2);
    pulse_reset();
  endtask : apply_reset

endclass : ahb2apb_virtual_preset_mid_second_transfer_seq

`endif
