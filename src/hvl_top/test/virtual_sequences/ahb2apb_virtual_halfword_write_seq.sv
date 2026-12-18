`ifndef AHB2APB_VIRTUAL_HALFWORD_WRITE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_HALFWORD_WRITE_SEQ_INCLUDED_

// Halfword write through the bridge to a random slave
class ahb2apb_virtual_halfword_write_seq extends ahb2apb_virtual_base_seq;
  `uvm_object_utils(ahb2apb_virtual_halfword_write_seq)

  ahb_master_halfword_write_seq ahb_master_halfword_write_seq_h;

  rand int unsigned slave_idx;
  constraint slave_idx_c { slave_idx < NO_OF_SLAVES; }

  rand bit [1:0] byte_offset;
  constraint byte_offset_c { byte_offset inside {0, 2}; }

  extern function new(string name = "ahb2apb_virtual_halfword_write_seq");
  extern task body();

endclass : ahb2apb_virtual_halfword_write_seq


function ahb2apb_virtual_halfword_write_seq::new(string name = "ahb2apb_virtual_halfword_write_seq");
  super.new(name);
endfunction : new

task ahb2apb_virtual_halfword_write_seq::body();
  if (!this.randomize()) begin
    `uvm_error(get_type_name(), "Randomization failed : ahb2apb_virtual_halfword_write_seq")
  end
  super.body();
  ahb_master_halfword_write_seq_h = ahb_master_halfword_write_seq::type_id::create("ahb_master_halfword_write_seq_h");

  foreach(p_sequencer.apb_slave_seqr_h[i]) begin
    automatic int slv = i;
    fork
      begin
        apb_slave_write_seq slv_seq_h;
        forever begin
          slv_seq_h = apb_slave_write_seq::type_id::create($sformatf("apb_slave_write_seq_h[%0d]", slv));
          if(!slv_seq_h.randomize() with {choose_packet_data_seq == 1;}) begin
            `uvm_error(get_type_name(), "Randomization failed : Inside ahb2apb_virtual_halfword_write_seq")
          end
          slv_seq_h.start(p_sequencer.apb_slave_seqr_h[slv]);
        end
      end
    join_none
  end

  if(!ahb_master_halfword_write_seq_h.randomize() with {
       address_seq == SLAVE_BASE_ADDRESS + (slave_idx * SLAVE_ADDRESS_RANGE) + 32'h990 + byte_offset;
     }) begin
    `uvm_error(get_type_name(), "Randomization failed : Inside ahb2apb_virtual_halfword_write_seq.sv")
  end
  `uvm_info(get_type_name(), $sformatf("Starting halfword AHB write to APB slave[%0d] haddr=0x%0h",
                                       slave_idx, ahb_master_halfword_write_seq_h.address_seq), UVM_LOW)
  ahb_master_halfword_write_seq_h.start(p_sequencer.ahb_master_seqr_h);

endtask : body

`endif
