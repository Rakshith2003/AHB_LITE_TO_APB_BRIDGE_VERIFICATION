`ifndef AHB2APB_VIRTUAL_WRITE_READ_MEMORY_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_WRITE_READ_MEMORY_SEQ_INCLUDED_

// Write then read back through slave memory (data integrity)
class ahb2apb_virtual_write_read_memory_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_write_read_memory_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_write_read_memory_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    int unsigned slv_q[$] = '{2, 6};

    // Scoreboard keeps a memory model and checks every read against the last write
    p_sequencer.ahb2apb_env_cfg_h.check_memory = 1'b1;
    slave_use_memory = 1;

    foreach (slv_q[k]) begin
      bit [ADDRESS_WIDTH-1:0] a = slave_addr(slv_q[k], 'h80);
      void'(add_tx(a,     HSIZE_WORD,     WRITE));
      void'(add_tx(a,     HSIZE_WORD,     READ));
      void'(add_tx(a + 1, HSIZE_BYTE,     WRITE));
      void'(add_tx(a,     HSIZE_WORD,     READ));
      void'(add_tx(a + 2, HSIZE_HALFWORD, WRITE));
      void'(add_tx(a + 3, HSIZE_BYTE,     READ));
      void'(add_tx(a,     HSIZE_HALFWORD, READ));
      void'(add_tx(a + 4, HSIZE_WORD,     WRITE));
      void'(add_tx(a + 8, HSIZE_WORD,     WRITE));
      void'(add_tx(a + 4, HSIZE_WORD,     READ));
      void'(add_tx(a + 8, HSIZE_WORD,     READ));
    end
    foreach (slv_q[k]) void'(add_tx(slave_addr(slv_q[k], 'h80), HSIZE_WORD, READ));
  endfunction : build_scenario

endclass : ahb2apb_virtual_write_read_memory_seq

`endif
