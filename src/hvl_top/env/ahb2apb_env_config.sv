`ifndef AHB2APB_ENV_CONFIG_INCLUDED_
`define AHB2APB_ENV_CONFIG_INCLUDED_

// Environment configuration
class ahb2apb_env_config extends uvm_object;
  `uvm_object_utils(ahb2apb_env_config)

  bit has_scoreboard = 1;

  bit has_virtual_seqr = 1;

  int no_of_slaves;

  ahb_master_agent_config ahb_master_agent_cfg_h;

  apb_slave_agent_config apb_slave_agent_cfg_h[];

  // Scoreboard expectations (bit i = slave[i]). Defaults: every transfer must complete normally.
  // A virtual sequence sets these for its scenario before it starts traffic; the scoreboard reads them.
  //   apb_timeout_expected[i] : every transfer to slave[i] must time out (HRESP=ERROR, no APB transfer)
  //   apb_timeout_allowed[i]  : a transfer to slave[i] may time out (wait states at the timeout limit,
  //                             or the transfer is cut by a reset)
  //   apb_orphans_allowed     : APB transfers allowed to have no matching AHB transfer (cut by a reset)
  //   check_memory            : check every read against the last write to the same byte
  slave_mask_t apb_timeout_expected;
  slave_mask_t apb_timeout_allowed;
  int unsigned apb_orphans_allowed;
  bit          check_memory;

  extern function new(string name = "ahb2apb_env_config");
  extern function void do_print(uvm_printer printer);

endclass : ahb2apb_env_config

function ahb2apb_env_config::new(string name = "ahb2apb_env_config");
  super.new(name);
endfunction : new

function void ahb2apb_env_config::do_print(uvm_printer printer);
  super.do_print(printer);

  printer.print_field ("has_scoreboard",   has_scoreboard,   $bits(has_scoreboard),   UVM_DEC);
  printer.print_field ("has_virtual_seqr", has_virtual_seqr, $bits(has_virtual_seqr), UVM_DEC);
  printer.print_field ("no_of_slaves",     no_of_slaves,     $bits(no_of_slaves),     UVM_DEC);
  printer.print_field ("apb_timeout_expected", apb_timeout_expected, $bits(apb_timeout_expected), UVM_BIN);
  printer.print_field ("apb_timeout_allowed",  apb_timeout_allowed,  $bits(apb_timeout_allowed),  UVM_BIN);
  printer.print_field ("apb_orphans_allowed",  apb_orphans_allowed,  $bits(apb_orphans_allowed),  UVM_DEC);
  printer.print_field ("check_memory",         check_memory,         $bits(check_memory),         UVM_DEC);

endfunction : do_print

`endif
