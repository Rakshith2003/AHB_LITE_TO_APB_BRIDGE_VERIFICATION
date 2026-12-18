`ifndef AHB_MASTER_SEQUENCER_INCLUDED_
`define AHB_MASTER_SEQUENCER_INCLUDED_

// AHB-Lite master sequencer
class ahb_master_sequencer extends uvm_sequencer #(ahb_master_tx);
  `uvm_component_utils(ahb_master_sequencer)

  function new(string name = "ahb_master_sequencer",uvm_component parent = null);
    super.new(name, parent);
  endfunction

endclass : ahb_master_sequencer

`endif
