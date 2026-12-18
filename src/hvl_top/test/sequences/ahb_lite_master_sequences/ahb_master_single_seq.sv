`ifndef AHB_MASTER_SINGLE_SEQ_INCLUDE_
`define AHB_MASTER_SINGLE_SEQ_INCLUDE_

// One AHB transfer controlled by knobs
class ahb_master_single_seq extends ahb_master_base_seq;
  `uvm_object_utils(ahb_master_single_seq)

  rand bit [ADDRESS_WIDTH-1:0] address_seq;
  rand ahb_hsize_e             hsize_seq;
  rand tx_type_e               hwrite_seq;

  extern function new(string name = "ahb_master_single_seq");
  extern task body();

endclass : ahb_master_single_seq

function ahb_master_single_seq::new(string name = "ahb_master_single_seq");
  super.new(name);
endfunction : new

task ahb_master_single_seq::body();
  super.body();

  req = ahb_master_tx::type_id::create("req");

  start_item(req);

  if (!req.randomize() with {
        haddr  == address_seq;
        hsize  == hsize_seq;
        hwrite == hwrite_seq;
        (hwrite == READ) -> (hwdata == '0);
      }) begin
    `uvm_fatal("AHB", "Randomization failed");
  end

  `uvm_info(get_type_name(), $sformatf("AHB %s request :\n%s", hwrite_seq.name(), req.sprint()), UVM_MEDIUM)

  finish_item(req);

endtask : body

`endif
