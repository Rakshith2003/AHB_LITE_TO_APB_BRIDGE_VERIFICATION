`ifndef APB_SLAVE_BASE_SEQ_INCLUDED_
`define APB_SLAVE_BASE_SEQ_INCLUDED_

// APB slave base sequence
class apb_slave_base_seq extends uvm_sequence#(apb_slave_tx);
  `uvm_object_utils(apb_slave_base_seq)

  extern function new(string name = "apb_slave_base_seq");

endclass : apb_slave_base_seq

function apb_slave_base_seq::new(string name = "apb_slave_base_seq");
  super.new(name);
endfunction : new

`endif
