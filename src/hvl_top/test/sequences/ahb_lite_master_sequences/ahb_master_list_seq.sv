`ifndef AHB_MASTER_LIST_SEQ_INCLUDE_
`define AHB_MASTER_LIST_SEQ_INCLUDE_

// Sends a directed list of AHB items (tx_q)
class ahb_master_list_seq extends ahb_master_base_seq;
  `uvm_object_utils(ahb_master_list_seq)

  ahb_master_tx tx_q[$];
  bit           pipelined = 0;
  int unsigned  delay_ns[int];

  extern function new(string name = "ahb_master_list_seq");
  extern task body();

endclass : ahb_master_list_seq


function ahb_master_list_seq::new(string name = "ahb_master_list_seq");
  super.new(name);
endfunction : new

task ahb_master_list_seq::body();
  super.body();

  foreach (tx_q[i]) begin
    if (delay_ns.exists(i)) #(delay_ns[i] * 1ns);

    req = tx_q[i];

    start_item(req);

    if (req.hwrite == WRITE) begin
      if (!req.randomize(hwdata)) `uvm_fatal("AHB", "Randomization of hwdata failed")
    end
    else begin
      req.hwdata = '0;
    end

    req.b2b = pipelined && (i != tx_q.size() - 1);

    finish_item(req);
  end

  foreach (tx_q[i]) tx_q[i].done_e.wait_on();

endtask : body

`endif
