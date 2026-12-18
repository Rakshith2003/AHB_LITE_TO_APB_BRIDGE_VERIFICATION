`ifndef AHB2APB_VIRTUAL_UNSUPPORTED_HSIZE_WRITE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_UNSUPPORTED_HSIZE_WRITE_SEQ_INCLUDED_

// Single write with HSIZE wider than the 32-bit bus
class ahb2apb_virtual_unsupported_hsize_write_seq extends ahb2apb_virtual_single_seq;
  `uvm_object_utils(ahb2apb_virtual_unsupported_hsize_write_seq)

  // Scenario constraints
  constraint scenario_c {
    hwrite_seq  == WRITE;
    hsize_seq inside {[HSIZE_DWORD : HSIZE_32WORD]};
    byte_offset == 2'b00;
  }

  // Constructor
  function new(string name = "ahb2apb_virtual_unsupported_hsize_write_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_unsupported_hsize_write_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_unsupported_hsize_write_seq

`endif
