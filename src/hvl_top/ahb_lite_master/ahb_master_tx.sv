`ifndef AHB_MASTER_TX_INCLUDED_
`define AHB_MASTER_TX_INCLUDED_

// AHB-Lite transaction (request + response fields)
class ahb_master_tx extends uvm_sequence_item;

  rand bit [AHB_ADDR_WIDTH-1:0] haddr;
  rand bit [AHB_DATA_WIDTH-1:0] hwdata;
  rand tx_type_e                hwrite;
  rand ahb_hsize_e              hsize;
  rand ahb_hburst_e             hburst;
  rand ahb_htrans_e             htrans;

       bit [AHB_DATA_WIDTH-1:0] hrdata;
       ahb_hresp_e              hresp;

       bit                      hsel = 1'b1;

       bit                      b2b;

  uvm_event                     done_e;

  constraint htrans_c { soft htrans == HTRANS_NONSEQ; }
  constraint hburst_c { soft hburst == HBURST_SINGLE; }

  constraint hsize_c { soft hsize inside {HSIZE_BYTE, HSIZE_HALFWORD, HSIZE_WORD}; }

  constraint haddr_align_c {
    soft ((hsize != HSIZE_HALFWORD) || (haddr[0]   == 1'b0));
    soft ((hsize != HSIZE_WORD)     || (haddr[1:0] == 2'b00));
  }

  `uvm_object_utils_begin(ahb_master_tx)
    `uvm_field_int (haddr,                UVM_ALL_ON | UVM_HEX)
    `uvm_field_int (hwdata,               UVM_ALL_ON | UVM_HEX)
    `uvm_field_enum(tx_type_e,    hwrite, UVM_ALL_ON)
    `uvm_field_enum(ahb_hsize_e,  hsize,  UVM_ALL_ON)
    `uvm_field_enum(ahb_hburst_e, hburst, UVM_ALL_ON)
    `uvm_field_enum(ahb_htrans_e, htrans, UVM_ALL_ON)
    `uvm_field_int (hrdata,               UVM_ALL_ON | UVM_HEX)
    `uvm_field_enum(ahb_hresp_e,  hresp,  UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "ahb_master_tx");
    super.new(name);
    done_e = new("done_e");
  endfunction : new

endclass : ahb_master_tx

`endif
