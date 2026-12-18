`ifndef AHB2APB_VIRTUAL_PSLVERR_WRITE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_PSLVERR_WRITE_SEQ_INCLUDED_

// Single write where the APB slave returns PSLVERR
class ahb2apb_virtual_pslverr_write_seq extends ahb2apb_virtual_single_seq;
  `uvm_object_utils(ahb2apb_virtual_pslverr_write_seq)

  // Scenario constraints
  constraint scenario_c {
    hwrite_seq  == WRITE;
    pslverr_seq == ERROR;
  }

  // Constructor
  function new(string name = "ahb2apb_virtual_pslverr_write_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_pslverr_write_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_pslverr_write_seq

`endif
