`ifndef APB_SLAVE_VSEQUENCER_INCLUDED_
`define APB_SLAVE_VSEQUENCER_INCLUDED_

// Virtual sequencer wrapper for the APB slave sequencer
class apb_slave_vsequencer extends uvm_sequencer;
  `uvm_component_utils(apb_slave_vsequencer)

  extern function new(string name = "apb_slave_vsequencer", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);

endclass : apb_slave_vsequencer

function apb_slave_vsequencer::new(string name = "apb_slave_vsequencer",uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void apb_slave_vsequencer::build_phase(uvm_phase phase);
  super.build_phase(phase);
endfunction : build_phase

function void apb_slave_vsequencer::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
endfunction : connect_phase

`endif
