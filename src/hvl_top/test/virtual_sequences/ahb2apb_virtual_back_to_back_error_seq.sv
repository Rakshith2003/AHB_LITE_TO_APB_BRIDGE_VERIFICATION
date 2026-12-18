`ifndef AHB2APB_VIRTUAL_BACK_TO_BACK_ERROR_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_BACK_TO_BACK_ERROR_SEQ_INCLUDED_

// Back-to-back transfers with half of the slaves returning PSLVERR
class ahb2apb_virtual_back_to_back_error_seq extends ahb2apb_virtual_b2b_seq;
  `uvm_object_utils(ahb2apb_virtual_back_to_back_error_seq)

  // 8 to 16 transfers
  constraint num_tx_c { num_tx inside {[8:16]}; }

  // Half of the slaves answer PSLVERR (replaces the all-OKAY constraint of the parent)
  constraint slave_pslverr_c { slave_pslverr.sum() with (int'(item == ERROR)) == NO_OF_SLAVES / 2; }

  // Constructor
  function new(string name = "ahb2apb_virtual_back_to_back_error_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    pipelined = 1;
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_back_to_back_error_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_back_to_back_error_seq

`endif
