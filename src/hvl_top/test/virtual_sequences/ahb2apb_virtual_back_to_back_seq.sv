`ifndef AHB2APB_VIRTUAL_BACK_TO_BACK_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_BACK_TO_BACK_SEQ_INCLUDED_

// Random pipelined back-to-back AHB transfers
class ahb2apb_virtual_back_to_back_seq extends ahb2apb_virtual_b2b_seq;
  `uvm_object_utils(ahb2apb_virtual_back_to_back_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_back_to_back_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    pipelined = 1;
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_back_to_back_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_back_to_back_seq

`endif
