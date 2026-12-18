`ifndef AHB2APB_VIRTUAL_TIMEOUT_READ_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_TIMEOUT_READ_SEQ_INCLUDED_

// Single read where PREADY stays low past the bridge timeout
class ahb2apb_virtual_timeout_read_seq extends ahb2apb_virtual_single_seq;
  `uvm_object_utils(ahb2apb_virtual_timeout_read_seq)

  // Scenario constraints
  constraint scenario_c {
    hwrite_seq      == READ;
    wait_states_seq inside {[BRIDGE_TIMEOUT_CYCLES+4 : 40]};
  }

  // Constructor
  function new(string name = "ahb2apb_virtual_timeout_read_seq");
    super.new(name);
  endfunction : new

  // Body
  task body();
    // Every slave must time out : scoreboard expects HRESP=ERROR and no APB transfer
    p_sequencer.ahb2apb_env_cfg_h.apb_timeout_expected = '1;
    if (!this.randomize()) begin
      `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_timeout_read_seq")
    end
    super.body();
  endtask : body

endclass : ahb2apb_virtual_timeout_read_seq

`endif
