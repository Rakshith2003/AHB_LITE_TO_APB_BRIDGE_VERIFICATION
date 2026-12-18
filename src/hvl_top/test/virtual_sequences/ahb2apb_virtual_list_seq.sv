`ifndef AHB2APB_VIRTUAL_LIST_SEQ_INCLUDED_
`define AHB2APB_VIRTUAL_LIST_SEQ_INCLUDED_

// Runs the directed transfer list and per-slave APB responses
class ahb2apb_virtual_list_seq extends ahb2apb_virtual_base_seq;
  `uvm_object_utils(ahb2apb_virtual_list_seq)

  ahb_master_list_seq ahb_master_list_seq_h;

  ahb_master_tx tx_q[$];
  bit           pipelined;
  int unsigned  delay_ns[int];

  slave_error_e slave_pslverr  [NO_OF_SLAVES];
  int unsigned  slave_wait_min [NO_OF_SLAVES];
  int unsigned  slave_wait_max [NO_OF_SLAVES];
  bit           slave_use_memory;

  extern function new(string name = "ahb2apb_virtual_list_seq");
  extern function ahb_master_tx add_tx(bit [ADDRESS_WIDTH-1:0] haddr,
                                       ahb_hsize_e  hsize,
                                       tx_type_e    hwrite,
                                       ahb_htrans_e htrans = HTRANS_NONSEQ,
                                       bit          hsel   = 1'b1,
                                       ahb_hburst_e hburst = HBURST_SINGLE);
  extern function bit [ADDRESS_WIDTH-1:0] slave_addr(int unsigned slv, bit [ADDRESS_WIDTH-1:0] offset);
  extern function void delay_next(int unsigned ns);
  extern virtual function void build_scenario();
  extern task body();

endclass : ahb2apb_virtual_list_seq


function ahb2apb_virtual_list_seq::new(string name = "ahb2apb_virtual_list_seq");
  super.new(name);
  foreach (slave_pslverr[s]) begin
    slave_pslverr[s]  = NO_ERROR;
    slave_wait_min[s] = 0;
    slave_wait_max[s] = 3;
  end
endfunction : new

function ahb_master_tx ahb2apb_virtual_list_seq::add_tx(bit [ADDRESS_WIDTH-1:0] haddr,
                                                        ahb_hsize_e  hsize,
                                                        tx_type_e    hwrite,
                                                        ahb_htrans_e htrans = HTRANS_NONSEQ,
                                                        bit          hsel   = 1'b1,
                                                        ahb_hburst_e hburst = HBURST_SINGLE);
  ahb_master_tx tx = ahb_master_tx::type_id::create($sformatf("tx_q[%0d]", tx_q.size()));
  tx.haddr  = haddr;
  tx.hsize  = hsize;
  tx.hwrite = hwrite;
  tx.htrans = htrans;
  tx.hsel   = hsel;
  tx.hburst = hburst;
  tx_q.push_back(tx);
  return tx;
endfunction : add_tx

function bit [ADDRESS_WIDTH-1:0] ahb2apb_virtual_list_seq::slave_addr(int unsigned slv, bit [ADDRESS_WIDTH-1:0] offset);
  return SLAVE_BASE_ADDRESS + (slv * SLAVE_ADDRESS_RANGE) + offset;
endfunction : slave_addr

function void ahb2apb_virtual_list_seq::delay_next(int unsigned ns);
  delay_ns[tx_q.size()] = ns;
endfunction : delay_next

// Fills tx_q and the slave settings; overridden by the scenario sequences
function void ahb2apb_virtual_list_seq::build_scenario();
endfunction : build_scenario

task ahb2apb_virtual_list_seq::body();
  super.body();
  build_scenario();
  ahb_master_list_seq_h = ahb_master_list_seq::type_id::create("ahb_master_list_seq_h");

  foreach(p_sequencer.apb_slave_seqr_h[i]) begin
    automatic int slv = i;
    fork
      begin
        apb_slave_resp_seq slv_seq_h;
        forever begin
          slv_seq_h = apb_slave_resp_seq::type_id::create($sformatf("apb_slave_resp_seq_h[%0d]", slv));
          if(!slv_seq_h.randomize() with {pslverr_seq            == slave_pslverr[slv];
                                          wait_states_seq inside {[slave_wait_min[slv] : slave_wait_max[slv]]};
                                          choose_packet_data_seq == !slave_use_memory;}) begin
            `uvm_error(get_type_name(), "Randomization failed : apb_slave_resp_seq")
          end
          slv_seq_h.start(p_sequencer.apb_slave_seqr_h[slv]);
        end
      end
    join_none
  end

  `uvm_info(get_type_name(), $sformatf("Sending %0d directed AHB items%s", tx_q.size(),
                                       pipelined ? " back-to-back" : ""), UVM_LOW)

  ahb_master_list_seq_h.tx_q      = tx_q;
  ahb_master_list_seq_h.pipelined = pipelined;
  ahb_master_list_seq_h.delay_ns  = delay_ns;
  ahb_master_list_seq_h.start(p_sequencer.ahb_master_seqr_h);

endtask : body

`endif
