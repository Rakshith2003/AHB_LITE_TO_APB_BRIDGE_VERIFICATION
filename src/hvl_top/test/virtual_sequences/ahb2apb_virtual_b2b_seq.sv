`ifndef AHB2APB_VIRTUAL_B2B_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_B2B_SEQ_INCLUDED_

// Random single transfers through the bridge, pipelined or not
class ahb2apb_virtual_b2b_seq extends ahb2apb_virtual_base_seq;
  `uvm_object_utils(ahb2apb_virtual_b2b_seq)

  ahb_master_b2b_seq ahb_master_b2b_seq_h;

  bit pipelined = 1;

  int unsigned b2b_pct      = 100;
  int unsigned unmapped_pct = 0;
  int unsigned pslverr_pct  = 0;
  int unsigned max_wait     = 3;

  rand int unsigned num_tx;
  constraint num_tx_c { soft num_tx inside {[4:10]}; }

  rand slave_error_e slave_pslverr[NO_OF_SLAVES];
  constraint slave_pslverr_c { foreach (slave_pslverr[s]) soft slave_pslverr[s] == NO_ERROR; }

  extern function new(string name = "ahb2apb_virtual_b2b_seq");
  extern task body();

endclass : ahb2apb_virtual_b2b_seq


function ahb2apb_virtual_b2b_seq::new(string name = "ahb2apb_virtual_b2b_seq");
  super.new(name);
endfunction : new

task ahb2apb_virtual_b2b_seq::body();
  super.body();
  ahb_master_b2b_seq_h = ahb_master_b2b_seq::type_id::create("ahb_master_b2b_seq_h");

  foreach(p_sequencer.apb_slave_seqr_h[i]) begin
    automatic int slv = i;
    fork
      begin
        apb_slave_resp_seq slv_seq_h;
        forever begin
          slv_seq_h = apb_slave_resp_seq::type_id::create($sformatf("apb_slave_resp_seq_h[%0d]", slv));
          if (pslverr_pct != 0) slv_seq_h.pslverr_seq_c.constraint_mode(0);
          if(!slv_seq_h.randomize() with {
               wait_states_seq inside {[0:max_wait]};
               if (pslverr_pct == 0) pslverr_seq == slave_pslverr[slv];
               else                  pslverr_seq dist {ERROR := pslverr_pct, NO_ERROR := 100 - pslverr_pct};
             }) begin
            `uvm_error(get_type_name(), "Randomization failed : apb_slave_resp_seq")
          end
          slv_seq_h.start(p_sequencer.apb_slave_seqr_h[slv]);
        end
      end
    join_none
  end

  ahb_master_b2b_seq_h.pipelined    = pipelined;
  ahb_master_b2b_seq_h.b2b_pct      = b2b_pct;
  ahb_master_b2b_seq_h.unmapped_pct = unmapped_pct;
  if(!ahb_master_b2b_seq_h.randomize() with {num_tx == local::num_tx;}) begin
    `uvm_error(get_type_name(), "Randomization failed : ahb_master_b2b_seq")
  end
  ahb_master_b2b_seq_h.start(p_sequencer.ahb_master_seqr_h);

endtask : body

`endif
