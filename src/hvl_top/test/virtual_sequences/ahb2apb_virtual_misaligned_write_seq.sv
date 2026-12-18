`ifndef AHB2APB_VIRTUAL_MISALIGNED_WRITE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_MISALIGNED_WRITE_SEQ_INCLUDED_

// Single write not aligned to its size
class ahb2apb_virtual_misaligned_write_seq extends ahb2apb_virtual_single_seq;
  `uvm_object_utils(ahb2apb_virtual_misaligned_write_seq)

  // Scenario constraints
  constraint scenario_c {
    hwrite_seq == WRITE;
    hsize_seq inside {HSIZE_HALFWORD, HSIZE_WORD};
  }

  // Misaligned offset (replaces the aligned-offset constraint of the parent)
  constraint byte_offset_align_c {
    (hsize_seq == HSIZE_HALFWORD) -> (byte_offset[0] == 1'b1);
    (hsize_seq == HSIZE_WORD)     -> (byte_offset    != 2'b00);
  }

  // Constructor
  function new(string name = "ahb2apb_virtual_misaligned_write_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_misaligned_write_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_misaligned_write_seq

`endif
