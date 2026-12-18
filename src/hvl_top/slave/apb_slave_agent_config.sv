`ifndef APB_SLAVE_AGENT_CONFIG_INCLUDED_
`define APB_SLAVE_AGENT_CONFIG_INCLUDED_

// Configuration for the APB slave agent
class apb_slave_agent_config extends uvm_object;

  `uvm_object_utils(apb_slave_agent_config)

  uvm_active_passive_enum is_active = UVM_ACTIVE;

  int slave_id;

  bit has_coverage;

  bit slave_selected;

  bit [ADDRESS_WIDTH-1:0]max_address;

  bit [ADDRESS_WIDTH-1:0]min_address;

  bit [7:0]slave_memory[longint];

  bit [DATA_WIDTH-1:0]paddr;

  extern function new(string name = "apb_slave_agent_config");
  extern function void do_print(uvm_printer printer);
  extern virtual task slave_memory_task(bit [ADDRESS_WIDTH-1:0]slave_address, bit [DATA_WIDTH-1:0]data);

endclass : apb_slave_agent_config

function apb_slave_agent_config::new(string name = "apb_slave_agent_config");
  super.new(name);
endfunction : new

function void apb_slave_agent_config::do_print(uvm_printer printer);
  super.do_print(printer);

  printer.print_string ("is_active",is_active.name());
  printer.print_field ("slave_id",slave_id,$bits(slave_id),UVM_DEC);
  printer.print_field ("has_coverage",has_coverage,$bits(has_coverage),UVM_DEC);
  printer.print_field ("max_address",max_address,$bits(max_address),UVM_HEX);
  printer.print_field ("min_address",min_address,$bits(max_address),UVM_HEX);

endfunction : do_print

task apb_slave_agent_config::slave_memory_task(bit [ADDRESS_WIDTH-1:0]slave_address, bit [DATA_WIDTH-1:0]data);
  slave_memory[slave_address] = data;
endtask : slave_memory_task

`endif
