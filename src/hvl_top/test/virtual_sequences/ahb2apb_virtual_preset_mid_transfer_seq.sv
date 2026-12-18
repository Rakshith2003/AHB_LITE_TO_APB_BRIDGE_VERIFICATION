`ifndef AHB2APB_VIRTUAL_PRESET_MID_TRANSFER_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_PRESET_MID_TRANSFER_SEQ_INCLUDED_

// PRESETn pulsed during an APB access phase
class ahb2apb_virtual_preset_mid_transfer_seq extends ahb2apb_virtual_reset_base_seq;
  `uvm_object_utils(ahb2apb_virtual_preset_mid_transfer_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_preset_mid_transfer_seq");
    super.new(name);
  endfunction : new

  // Pulse PRESETn
  virtual function string reset_domain();
    return "P";
  endfunction : reset_domain

endclass : ahb2apb_virtual_preset_mid_transfer_seq

`endif
