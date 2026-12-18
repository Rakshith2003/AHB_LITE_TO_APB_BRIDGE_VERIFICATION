`ifndef AHB_MASTER_AGENT_CONFIG_INCLUDED_
`define AHB_MASTER_AGENT_CONFIG_INCLUDED_

// Configuration for the AHB-Lite master agent
class ahb_master_agent_config extends uvm_object;
  `uvm_object_utils(ahb_master_agent_config)

  uvm_active_passive_enum is_active = UVM_ACTIVE;

  bit has_coverage;

  function new(string name = "ahb_master_agent_config");
    super.new(name);
  endfunction : new

  function void do_print(uvm_printer printer);
    super.do_print(printer);
    printer.print_string("is_active", is_active.name());
    printer.print_field ("has_coverage", has_coverage, $bits(has_coverage), UVM_DEC);
  endfunction : do_print

endclass : ahb_master_agent_config

`endif
