`ifndef AHB2APB_VIRTUAL_INCR_BURST_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_INCR_BURST_SEQ_INCLUDED_

// Incrementing burst transfers
class ahb2apb_virtual_incr_burst_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_incr_burst_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_incr_burst_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    pipelined = 1;
    add_burst(slave_addr(3, 'h200), HSIZE_WORD,     WRITE, HBURST_INCR4, 4);
    add_burst(slave_addr(3, 'h200), HSIZE_WORD,     READ,  HBURST_INCR4, 4);
    add_burst(slave_addr(4, 'h300), HSIZE_HALFWORD, WRITE, HBURST_INCR,  3);
    add_burst(slave_addr(4, 'h300), HSIZE_HALFWORD, READ,  HBURST_INCR,  3);
  endfunction : build_scenario

  // Insert BUSY cycles between beats (overridden by ahb2apb_virtual_incr_burst_busy_seq)
  virtual function bit use_busy();
    return 0;
  endfunction : use_busy

  // Adds one burst of 'beats' beats (NONSEQ then SEQ)
  virtual function void add_burst(bit [ADDRESS_WIDTH-1:0] start, ahb_hsize_e sz, tx_type_e dir,
                                  ahb_hburst_e burst, int beats);
    int unsigned step = 1 << sz;
    for (int b = 0; b < beats; b++) begin
      if (b > 0 && use_busy()) begin
        void'(add_tx(start + b*step, sz, dir, HTRANS_BUSY, 1'b1, burst));
      end
      void'(add_tx(start + b*step, sz, dir, (b == 0) ? HTRANS_NONSEQ : HTRANS_SEQ, 1'b1, burst));
    end
    if (use_busy()) begin
      void'(add_tx(start + beats*step, sz, dir, HTRANS_IDLE, 1'b1, HBURST_SINGLE));
    end
  endfunction : add_burst

endclass : ahb2apb_virtual_incr_burst_seq

`endif
