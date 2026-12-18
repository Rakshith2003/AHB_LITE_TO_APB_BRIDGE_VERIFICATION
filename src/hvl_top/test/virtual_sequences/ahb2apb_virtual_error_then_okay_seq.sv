`ifndef AHB2APB_VIRTUAL_ERROR_THEN_OKAY_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_ERROR_THEN_OKAY_SEQ_INCLUDED_

// Every error response is followed by a normal transfer
class ahb2apb_virtual_error_then_okay_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_error_then_okay_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_error_then_okay_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    bit [ADDRESS_WIDTH-1:0] unmapped = SLAVE_BASE_ADDRESS + (NO_OF_SLAVES * SLAVE_ADDRESS_RANGE) + 'h100;

    slave_pslverr[0] = ERROR;
    slave_pslverr[1] = NO_ERROR;

    void'(add_tx(slave_addr(0, 'h10), HSIZE_WORD, WRITE));
    void'(add_tx(slave_addr(1, 'h10), HSIZE_WORD, WRITE));
    void'(add_tx(slave_addr(0, 'h20), HSIZE_WORD, READ));
    void'(add_tx(slave_addr(1, 'h20), HSIZE_WORD, READ));
    void'(add_tx(unmapped,            HSIZE_WORD, WRITE));
    void'(add_tx(slave_addr(1, 'h30), HSIZE_WORD, WRITE));
    void'(add_tx(unmapped + 4,        HSIZE_WORD, READ));
    void'(add_tx(slave_addr(1, 'h40), HSIZE_WORD, READ));
  endfunction : build_scenario

endclass : ahb2apb_virtual_error_then_okay_seq

`endif
