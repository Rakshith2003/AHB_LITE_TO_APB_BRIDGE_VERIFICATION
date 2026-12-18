`ifndef APB_SLAVE_READ_SEQ_INCLUDED_
`define APB_SLAVE_READ_SEQ_INCLUDED_

// APB slave response for a read
class apb_slave_read_seq extends apb_slave_base_seq;
  `uvm_object_utils(apb_slave_read_seq)

  rand bit choose_packet_data_seq;
  constraint choose_packet_data_seq_c {soft choose_packet_data_seq == 1;}

  extern function new(string name = "apb_slave_read_seq");
  extern task body();
endclass : apb_slave_read_seq

function apb_slave_read_seq::new(string name = "apb_slave_read_seq");
  super.new(name);
endfunction : new

task apb_slave_read_seq::body();
  req = apb_slave_tx::type_id::create("req");
  start_item(req);

  if(!req.randomize() with {req.choose_packet_data == choose_packet_data_seq;
                            req.pslverr            == NO_ERROR;}) begin
    `uvm_fatal("APB", "Rand failed");
  end
  finish_item(req);
endtask : body

`endif
