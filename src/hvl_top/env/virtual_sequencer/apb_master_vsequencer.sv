`ifndef AHB_MASTER_VSEQUENCER_INCLUDED_
`define AHB_MASTER_VSEQUENCER_INCLUDED_

// Virtual sequencer wrapper for the AHB master sequencer
class ahb_master_vsequencer extends uvm_sequencer;
  `uvm_component_utils(ahb_master_vsequencer)

  extern function new(string name = "ahb_master_vsequencer", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);

endclass : ahb_master_vsequencer

function ahb_master_vsequencer::new(string name = "ahb_master_vsequencer",uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void ahb_master_vsequencer::build_phase(uvm_phase phase);
  super.build_phase(phase);
endfunction : build_phase

function void ahb_master_vsequencer::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
endfunction : connect_phase

`endif
