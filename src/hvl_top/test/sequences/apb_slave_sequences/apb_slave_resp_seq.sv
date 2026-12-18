`ifndef APB_SLAVE_RESP_SEQ_INCLUDED_
`define APB_SLAVE_RESP_SEQ_INCLUDED_

// Generic APB slave responder with knobs for wait states and PSLVERR
class apb_slave_resp_seq extends apb_slave_base_seq;
  `uvm_object_utils(apb_slave_resp_seq)

  rand slave_error_e pslverr_seq;
  constraint pslverr_seq_c { soft pslverr_seq == NO_ERROR; }

  rand bit choose_packet_data_seq;
  constraint choose_packet_data_seq_c { soft choose_packet_data_seq == 1; }

  rand int unsigned wait_states_seq;
  constraint wait_states_seq_c { soft wait_states_seq inside {[0:3]}; }

  extern function new(string name = "apb_slave_resp_seq");
  extern task body();
endclass : apb_slave_resp_seq

function apb_slave_resp_seq::new(string name = "apb_slave_resp_seq");
  super.new(name);
endfunction : new

task apb_slave_resp_seq::body();
  req = apb_slave_tx::type_id::create("req");
  start_item(req);

  if(!req.randomize() with {req.choose_packet_data == choose_packet_data_seq;
                            req.pslverr            == pslverr_seq;
                            req.no_of_wait_states  == wait_states_seq;}) begin
    `uvm_fatal("APB", "Rand failed");
  end
  finish_item(req);
endtask : body

`endif
