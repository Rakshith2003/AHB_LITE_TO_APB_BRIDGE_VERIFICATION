`ifndef AHB2APB_VIRTUAL_DECODE_ERROR_WRITE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_DECODE_ERROR_WRITE_SEQ_INCLUDED_

// Single write to an unmapped address (expects a decode error)
class ahb2apb_virtual_decode_error_write_seq extends ahb2apb_virtual_single_seq;
  `uvm_object_utils(ahb2apb_virtual_decode_error_write_seq)

  // Scenario constraints
  constraint scenario_c {
    hwrite_seq == WRITE;
    address_seq >= SLAVE_BASE_ADDRESS + (NO_OF_SLAVES * SLAVE_ADDRESS_RANGE);
    address_seq[1:0] == byte_offset;
  }

  // Constructor
  function new(string name = "ahb2apb_virtual_decode_error_write_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_decode_error_write_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_decode_error_write_seq

`endif
