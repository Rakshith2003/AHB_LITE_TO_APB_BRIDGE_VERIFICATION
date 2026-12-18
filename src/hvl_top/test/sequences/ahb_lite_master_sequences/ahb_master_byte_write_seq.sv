`ifndef AHB_MASTER_BYTE_WRITE_SEQ_INCLUDE_
`define AHB_MASTER_BYTE_WRITE_SEQ_INCLUDE_

// Single byte AHB write
class ahb_master_byte_write_seq extends ahb_master_base_seq;
  `uvm_object_utils(ahb_master_byte_write_seq)

  rand bit [ADDRESS_WIDTH-1:0] address_seq;

  rand bit cont_write_read_seq;

  extern function new(string name = "ahb_master_byte_write_seq");
  extern task body();

endclass : ahb_master_byte_write_seq

function ahb_master_byte_write_seq::new(string name = "ahb_master_byte_write_seq");
  super.new(name);
endfunction : new

task ahb_master_byte_write_seq::body();
  super.body();

  req = ahb_master_tx::type_id::create("req");

  start_item(req);

  if (!req.randomize() with {
        haddr == address_seq;
        hsize == HSIZE_BYTE;
        hwrite == WRITE;
      }) begin
    `uvm_fatal("AHB", "Randomization failed");
  end

  `uvm_info(get_type_name(), $sformatf("AHB write request :\n%s", req.sprint()), UVM_MEDIUM)

  finish_item(req);

endtask : body

`endif
