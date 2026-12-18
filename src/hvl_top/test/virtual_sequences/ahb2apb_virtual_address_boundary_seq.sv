`ifndef AHB2APB_VIRTUAL_ADDRESS_BOUNDARY_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_ADDRESS_BOUNDARY_SEQ_INCLUDED_

// Accesses at the edges of every APB slave window and the address map
class ahb2apb_virtual_address_boundary_seq extends ahb2apb_virtual_list_seq;
  `uvm_object_utils(ahb2apb_virtual_address_boundary_seq)

  // Constructor
  function new(string name = "ahb2apb_virtual_address_boundary_seq");
    super.new(name);
  endfunction : new

  // Fills the transfer list
  virtual function void build_scenario();
    bit [ADDRESS_WIDTH-1:0] end_of_map = SLAVE_BASE_ADDRESS + (NO_OF_SLAVES * SLAVE_ADDRESS_RANGE);

    foreach (slave_wait_max[s]) slave_wait_max[s] = 1;

    // Mapped : first and last byte/word of every slave window
    for (int s = 0; s < NO_OF_SLAVES; s++) begin
      add_wr(slave_addr(s, 0),                       HSIZE_BYTE);
      add_wr(slave_addr(s, 0),                       HSIZE_WORD);
      add_wr(slave_addr(s, SLAVE_ADDRESS_RANGE - 4), HSIZE_WORD);
      add_wr(slave_addr(s, SLAVE_ADDRESS_RANGE - 1), HSIZE_BYTE);
    end

    // Unmapped : just past the map and the top of the address space
    add_wr(end_of_map,     HSIZE_WORD);
    add_wr(end_of_map + 1, HSIZE_BYTE);
    add_wr(32'hFFFF_FFFC,  HSIZE_WORD);
    add_wr(32'hFFFF_FFFF,  HSIZE_BYTE);
  endfunction : build_scenario

  // One write and one read at the same address
  virtual function void add_wr(bit [ADDRESS_WIDTH-1:0] a, ahb_hsize_e sz);
    void'(add_tx(a, sz, WRITE));
    void'(add_tx(a, sz, READ));
  endfunction : add_wr

endclass : ahb2apb_virtual_address_boundary_seq

`endif
