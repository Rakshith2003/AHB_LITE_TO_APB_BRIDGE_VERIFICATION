`ifndef AHB_MASTER_B2B_SEQ_INCLUDE_
`define AHB_MASTER_B2B_SEQ_INCLUDE_

// num_tx random single transfers, pipelined or not
class ahb_master_b2b_seq extends ahb_master_base_seq;
  `uvm_object_utils(ahb_master_b2b_seq)

  bit pipelined = 1;

  int unsigned b2b_pct = 100;

  int unsigned unmapped_pct = 0;

  rand int unsigned num_tx;
  constraint num_tx_c { soft num_tx inside {[4:10]}; }

  rand tx_type_e    hwrite_q[];
  rand ahb_hsize_e  hsize_q[];
  rand int unsigned slave_q[];
  rand bit [9:0]    word_q[];
  rand bit [1:0]    offset_q[];
  rand bit          b2b_q[];
  rand bit          unmapped_q[];

  constraint q_size_c {
    hwrite_q.size() == num_tx;
    hsize_q.size()  == num_tx;
    slave_q.size()  == num_tx;
    word_q.size()   == num_tx;
    offset_q.size() == num_tx;
    b2b_q.size()      == num_tx;
    unmapped_q.size() == num_tx;
  }

  constraint mix_c {
    foreach (b2b_q[i])      b2b_q[i]      dist {1 := b2b_pct,      0 := 100 - b2b_pct};
    foreach (unmapped_q[i]) unmapped_q[i] dist {1 := unmapped_pct, 0 := 100 - unmapped_pct};
  }

  constraint q_val_c {
    foreach (slave_q[i]) {
      slave_q[i] < NO_OF_SLAVES;
      hsize_q[i] inside {HSIZE_BYTE, HSIZE_HALFWORD, HSIZE_WORD};
      (hsize_q[i] == HSIZE_HALFWORD) -> (offset_q[i][0] == 1'b0);
      (hsize_q[i] == HSIZE_WORD)     -> (offset_q[i]    == 2'b00);
    }
  }

  extern function new(string name = "ahb_master_b2b_seq");
  extern task body();

endclass : ahb_master_b2b_seq

function ahb_master_b2b_seq::new(string name = "ahb_master_b2b_seq");
  super.new(name);
endfunction : new

task ahb_master_b2b_seq::body();
  bit [ADDRESS_WIDTH-1:0] addr;

  super.body();

  `uvm_info(get_type_name(), $sformatf("Sending %0d transfers %s", num_tx,
                                       pipelined ? "back-to-back (pipelined)" : "with IDLE gaps"), UVM_LOW)

  for (int i = 0; i < num_tx; i++) begin
    addr = SLAVE_BASE_ADDRESS + ((unmapped_q[i] ? NO_OF_SLAVES : slave_q[i]) * SLAVE_ADDRESS_RANGE) + {word_q[i], offset_q[i]};

    req = ahb_master_tx::type_id::create($sformatf("req[%0d]", i));

    start_item(req);

    if (!req.randomize() with {
          haddr  == addr;
          hsize  == hsize_q[i];
          hwrite == hwrite_q[i];
          (hwrite == READ) -> (hwdata == '0);
        }) begin
      `uvm_fatal("AHB", "Randomization failed");
    end

    req.b2b = pipelined && b2b_q[i] && (i != num_tx - 1);

    `uvm_info(get_type_name(), $sformatf("[%0d/%0d] %s haddr=0x%0h hsize=%s hwdata=0x%0h b2b=%0b", i+1, num_tx,
                                         req.hwrite.name(), req.haddr, req.hsize.name(), req.hwdata, req.b2b), UVM_MEDIUM)

    finish_item(req);
  end

endtask : body

`endif
