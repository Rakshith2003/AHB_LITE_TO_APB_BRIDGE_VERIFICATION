`ifndef AHB2APB_VIRTUAL_NO_TRANSFER_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_NO_TRANSFER_SEQ_INCLUDED_

// IDLE/BUSY/unselected phases that must not start an APB transfer
class ahb2apb_virtual_no_transfer_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_no_transfer_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_no_transfer_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    void'(add_tx(slave_addr(1, 'h10), HSIZE_WORD, WRITE, HTRANS_IDLE,   1'b1));
    void'(add_tx(slave_addr(2, 'h10), HSIZE_WORD, READ,  HTRANS_BUSY,   1'b1));
    void'(add_tx(slave_addr(3, 'h10), HSIZE_WORD, WRITE, HTRANS_NONSEQ, 1'b0));
    void'(add_tx(slave_addr(4, 'h10), HSIZE_WORD, READ,  HTRANS_SEQ,    1'b0));
    void'(add_tx(slave_addr(5, 'h10), HSIZE_WORD, WRITE, HTRANS_NONSEQ, 1'b1));
    void'(add_tx(slave_addr(6, 'h10), HSIZE_WORD, READ,  HTRANS_IDLE,   1'b1));
    void'(add_tx(slave_addr(7, 'h10), HSIZE_WORD, WRITE, HTRANS_BUSY,   1'b0));
    void'(add_tx(slave_addr(5, 'h10), HSIZE_WORD, READ,  HTRANS_NONSEQ, 1'b1));
  endfunction : build_scenario

endclass : ahb2apb_virtual_no_transfer_seq

`endif
