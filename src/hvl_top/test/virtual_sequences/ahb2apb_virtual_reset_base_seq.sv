`ifndef AHB2APB_VIRTUAL_RESET_BASE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_RESET_BASE_SEQ_INCLUDED_

// Base for reset-in-the-middle-of-a-transfer sequences
// Item 0 goes to slave[0] (12 wait states) and is cut by the reset; the
// following items must complete normally. Slave[0] is allowed to time out
// and to leave one orphan APB transfer.
class ahb2apb_virtual_reset_base_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_reset_base_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_reset_base_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    // Only the transfer to slave[0] is cut by the reset
    p_sequencer.ahb2apb_env_cfg_h.apb_orphans_allowed = 1;
    p_sequencer.ahb2apb_env_cfg_h.apb_timeout_allowed = slave_mask_t'(1);

    fork
      super.body();
      apply_reset();
    join
  endtask : body

  // Which reset to pulse : "H" = HRESETn, "P" = PRESETn
  virtual function string reset_domain();
    return "H";
  endfunction : reset_domain

  // Fills the transfer list
  virtual function void build_scenario();
    slave_wait_min[0] = 12;
    slave_wait_max[0] = 12;

    void'(add_tx(slave_addr(0, 'h100), HSIZE_WORD, WRITE));
    delay_next(800);
    void'(add_tx(slave_addr(1, 'h100), HSIZE_WORD, WRITE));
    void'(add_tx(slave_addr(1, 'h104), HSIZE_WORD, READ));
    void'(add_tx(slave_addr(2, 'h100), HSIZE_HALFWORD, WRITE));
    void'(add_tx(slave_addr(2, 'h106), HSIZE_HALFWORD, READ));
  endfunction : build_scenario

  // Pulses the reset during the APB access phase of item 0
  virtual task apply_reset();
    p_sequencer.rst_vif.wait_apb_access(2);
    pulse_reset();
  endtask : apply_reset

  // Pulses HRESETn or PRESETn
  virtual task pulse_reset();
    `uvm_info(get_type_name(), $sformatf("Asserting %sRESETn in the APB access phase", reset_domain()), UVM_LOW)
    if (reset_domain() == "H") p_sequencer.rst_vif.pulse_hreset(3);
    else                       p_sequencer.rst_vif.pulse_preset(2);
    `uvm_info(get_type_name(), $sformatf("%sRESETn released", reset_domain()), UVM_LOW)
  endtask : pulse_reset

endclass : ahb2apb_virtual_reset_base_seq

`endif
