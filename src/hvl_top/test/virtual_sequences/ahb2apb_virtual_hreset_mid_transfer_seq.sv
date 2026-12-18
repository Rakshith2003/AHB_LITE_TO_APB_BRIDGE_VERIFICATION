`ifndef AHB2APB_VIRTUAL_HRESET_MID_TRANSFER_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_HRESET_MID_TRANSFER_SEQ_INCLUDED_

// HRESETn pulsed during an APB access phase
class ahb2apb_virtual_hreset_mid_transfer_seq extends ahb2apb_virtual_reset_base_seq;
  `uvm_object_utils(ahb2apb_virtual_hreset_mid_transfer_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_hreset_mid_transfer_seq");
    super.new(name);
  endfunction : new

  // Pulse HRESETn
  virtual function string reset_domain();
    return "H";
  endfunction : reset_domain

endclass : ahb2apb_virtual_hreset_mid_transfer_seq

`endif
