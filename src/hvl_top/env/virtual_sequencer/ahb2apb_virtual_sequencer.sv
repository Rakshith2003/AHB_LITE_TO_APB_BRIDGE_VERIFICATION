`ifndef AHB2APB_VIRTUAL_SEQUENCER_INCLUDED_
`define AHB2APB_VIRTUAL_SEQUENCER_INCLUDED_

// Virtual sequencer holding the AHB master and APB slave sequencers
class ahb2apb_virtual_sequencer extends uvm_sequencer#(uvm_sequence_item);
  `uvm_component_utils(ahb2apb_virtual_sequencer)

  ahb_master_sequencer ahb_master_seqr_h;

  apb_slave_sequencer apb_slave_seqr_h[];

  // Environment configuration (virtual sequences set the scoreboard expectations here)
  ahb2apb_env_config ahb2apb_env_cfg_h;

  // Reset control interface (used by the reset virtual sequences)
  virtual ahb2apb_reset_if rst_vif;

  extern function new(string name = "ahb2apb_virtual_sequencer", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);

endclass : ahb2apb_virtual_sequencer

function ahb2apb_virtual_sequencer::new(string name = "ahb2apb_virtual_sequencer",uvm_component parent = null);
  super.new(name, parent);
  apb_slave_seqr_h = new[NO_OF_SLAVES];
endfunction : new

function void ahb2apb_virtual_sequencer::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (!uvm_config_db #(virtual ahb2apb_reset_if)::get(this, "", "rst_vif", rst_vif))
    `uvm_fatal(get_type_name(), "rst_vif not set")
endfunction : build_phase

`endif
