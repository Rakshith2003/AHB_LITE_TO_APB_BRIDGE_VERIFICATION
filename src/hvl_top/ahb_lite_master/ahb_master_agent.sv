`ifndef AHB_MASTER_AGENT_INCLUDED_
`define AHB_MASTER_AGENT_INCLUDED_

// AHB-Lite master agent: sequencer, driver and monitor
class ahb_master_agent extends uvm_agent;
  ahb_master_driver    ahb_drv;
  ahb_master_sequencer ahb_seqr;
  ahb_master_monitor   ahb_mon;

  ahb_master_agent_config ahb_master_agent_cfg_h;

  `uvm_component_utils(ahb_master_agent)

  function new (string name = "ahb_master_agent", uvm_component parent);
    super.new(name, parent);
  endfunction:new

  function void build_phase(uvm_phase phase);
  super.build_phase(phase);
      if(ahb_master_agent_cfg_h == null) begin
        `uvm_fatal("AHB_AGENT", "ahb_master_agent_cfg_h is not set by the env")
      end

      if(ahb_master_agent_cfg_h.is_active == UVM_ACTIVE) begin
        ahb_drv  = ahb_master_driver::type_id::create("ahb_drv", this);
        ahb_seqr = ahb_master_sequencer::type_id::create("ahb_seqr", this);
      end
      ahb_mon = ahb_master_monitor::type_id::create("ahb_mon", this);
  endfunction:build_phase

  function void connect_phase(uvm_phase phase);
      if(ahb_master_agent_cfg_h.is_active == UVM_ACTIVE) begin
        ahb_drv.seq_item_port.connect(ahb_seqr.seq_item_export);
      end
  endfunction:connect_phase

endclass:ahb_master_agent

`endif
