`ifndef APB_SLAVE_SEQUENCER_INCLUDED_
`define APB_SLAVE_SEQUENCER_INCLUDED_

// APB slave sequencer
class apb_slave_sequencer extends uvm_sequencer#(apb_slave_tx);
  `uvm_component_utils(apb_slave_sequencer)

  apb_slave_agent_config apb_slave_agent_cfg_h;

  extern function new(string name = "apb_slave_sequencer", uvm_component parent = null);

endclass : apb_slave_sequencer

function apb_slave_sequencer::new(string name = "apb_slave_sequencer",uvm_component parent = null);
  super.new(name, parent);
endfunction : new

`endif
