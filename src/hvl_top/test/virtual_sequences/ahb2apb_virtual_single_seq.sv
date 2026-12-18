`ifndef AHB2APB_VIRTUAL_SINGLE_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_SINGLE_SEQ_INCLUDED_

// One knob-controlled transfer through the bridge
class ahb2apb_virtual_single_seq extends ahb2apb_virtual_base_seq;
  `uvm_object_utils(ahb2apb_virtual_single_seq)

  ahb_master_single_seq ahb_master_single_seq_h;

  rand tx_type_e   hwrite_seq;
  rand ahb_hsize_e hsize_seq;
  constraint hsize_seq_c { soft hsize_seq inside {HSIZE_BYTE, HSIZE_HALFWORD, HSIZE_WORD}; }

  rand int unsigned slave_idx;
  constraint slave_idx_c { slave_idx < NO_OF_SLAVES; }

  rand bit [9:0] word_idx;

  rand bit [1:0] byte_offset;
  constraint byte_offset_align_c {
    soft ((hsize_seq != HSIZE_HALFWORD) || (byte_offset[0] == 1'b0));
    soft ((hsize_seq != HSIZE_WORD)     || (byte_offset    == 2'b00));
  }

  rand bit [ADDRESS_WIDTH-1:0] address_seq;
  constraint address_seq_c {
    soft address_seq == SLAVE_BASE_ADDRESS + (slave_idx * SLAVE_ADDRESS_RANGE) + {word_idx, byte_offset};
  }

  rand slave_error_e pslverr_seq;
  constraint pslverr_seq_c { soft pslverr_seq == NO_ERROR; }

  rand int unsigned wait_states_seq;
  constraint wait_states_seq_c { soft wait_states_seq inside {[0:3]}; }

  extern function new(string name = "ahb2apb_virtual_single_seq");
  extern task body();

endclass : ahb2apb_virtual_single_seq


function ahb2apb_virtual_single_seq::new(string name = "ahb2apb_virtual_single_seq");
  super.new(name);
endfunction : new

task ahb2apb_virtual_single_seq::body();
  super.body();
  ahb_master_single_seq_h = ahb_master_single_seq::type_id::create("ahb_master_single_seq_h");

  foreach(p_sequencer.apb_slave_seqr_h[i]) begin
    automatic int slv = i;
    fork
      begin
        apb_slave_resp_seq slv_seq_h;
        forever begin
          slv_seq_h = apb_slave_resp_seq::type_id::create($sformatf("apb_slave_resp_seq_h[%0d]", slv));
          if(!slv_seq_h.randomize() with {pslverr_seq     == local::pslverr_seq;
                                          wait_states_seq == local::wait_states_seq;}) begin
            `uvm_error(get_type_name(), "Randomization failed : apb_slave_resp_seq")
          end
          slv_seq_h.start(p_sequencer.apb_slave_seqr_h[slv]);
        end
      end
    join_none
  end

  if(!ahb_master_single_seq_h.randomize() with {
       address_seq == local::address_seq;
       hsize_seq   == local::hsize_seq;
       hwrite_seq  == local::hwrite_seq;
     }) begin
    `uvm_error(get_type_name(), "Randomization failed : ahb_master_single_seq")
  end

  `uvm_info(get_type_name(), $sformatf("Starting AHB %s %s haddr=0x%0h (APB pslverr=%s wait_states=%0d)",
                                       hsize_seq.name(), hwrite_seq.name(), address_seq,
                                       pslverr_seq.name(), wait_states_seq), UVM_LOW)
  ahb_master_single_seq_h.start(p_sequencer.ahb_master_seqr_h);

endtask : body

`endif
