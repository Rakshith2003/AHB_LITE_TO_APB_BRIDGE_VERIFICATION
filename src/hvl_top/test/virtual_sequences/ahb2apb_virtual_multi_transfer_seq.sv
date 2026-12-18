`ifndef AHB2APB_VIRTUAL_MULTI_TRANSFER_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_MULTI_TRANSFER_SEQ_INCLUDED_

// Random transfers with IDLE between each (non-pipelined)
class ahb2apb_virtual_multi_transfer_seq extends ahb2apb_virtual_b2b_seq;
  `uvm_object_utils(ahb2apb_virtual_multi_transfer_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_multi_transfer_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    pipelined = 0;
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_multi_transfer_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_multi_transfer_seq

`endif
