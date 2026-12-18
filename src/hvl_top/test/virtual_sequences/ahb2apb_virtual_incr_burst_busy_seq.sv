`ifndef AHB2APB_VIRTUAL_INCR_BURST_BUSY_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_INCR_BURST_BUSY_SEQ_INCLUDED_

// INCR bursts with BUSY cycles between beats
class ahb2apb_virtual_incr_burst_busy_seq extends ahb2apb_virtual_incr_burst_seq;
  `uvm_object_utils(ahb2apb_virtual_incr_burst_busy_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_incr_burst_busy_seq");
    super.new(name);
  endfunction : new

  // Insert BUSY cycles between beats
  virtual function bit use_busy();
    return 1;
  endfunction : use_busy

endclass : ahb2apb_virtual_incr_burst_busy_seq

`endif
