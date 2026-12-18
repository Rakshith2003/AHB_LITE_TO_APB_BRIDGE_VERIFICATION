`ifndef AHB_IF_INCLUDED_
`define AHB_IF_INCLUDED_

// AHB-Lite master pin-level interface
interface ahb_master_interface(input logic HCLK);

  logic        HRESETn;

  logic        HSEL;
  logic [31:0] HADDR;
  logic [1:0]  HTRANS;
  logic        HWRITE;
  logic [2:0]  HSIZE;
  logic [2:0]  HBURST;
  logic [31:0] HWDATA;

  logic        HREADY;
  logic        HREADYOUT;
  logic [31:0] HRDATA;
  logic        HRESP;

  clocking driver_cb @(negedge HCLK);
    output HSEL;
    output HADDR;
    output HTRANS;
    output HWRITE;
    output HSIZE;
    output HBURST;
    output HWDATA;

    input  HREADY;
    input  HREADYOUT;
    input  HRDATA;
    input  HRESP;
    input  HRESETn;
  endclocking

  clocking monitor_cb @(posedge HCLK);
    input HRESETn;
    input HSEL;
    input HADDR;
    input HTRANS;
    input HWRITE;
    input HSIZE;
    input HBURST;
    input HWDATA;
    input HREADY;
    input HREADYOUT;
    input HRDATA;
    input HRESP;
  endclocking

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  property p_err_resp_cycle2;
    @(posedge HCLK) disable iff (HRESETn !== 1'b1)
      (HRESP === 1'b1 && HREADYOUT === 1'b0) |=> (HRESP === 1'b1 && HREADYOUT === 1'b1);
  endproperty

  property p_err_resp_cycle1_before_cycle2;
    @(posedge HCLK) disable iff (HRESETn !== 1'b1)
      (HRESP === 1'b1 && HREADYOUT === 1'b1) |-> $past(HRESP === 1'b1 && HREADYOUT === 1'b0);
  endproperty

  A_ERR_RESP_CYCLE2 : assert property (p_err_resp_cycle2)
    else `uvm_error("AHB_SVA", $sformatf("cycle1: HREADYOUT=%0b HRESP=%0b | cycle2: HREADYOUT=%0b HRESP=%0b | PROTOCOL VIOLATION",
                                         $past(HREADYOUT), $past(HRESP), $sampled(HREADYOUT), $sampled(HRESP)))

  A_ERR_RESP_CYCLE1_BEFORE_CYCLE2 : assert property (p_err_resp_cycle1_before_cycle2)
    else `uvm_error("AHB_SVA", $sformatf("cycle1: HREADYOUT=%0b HRESP=%0b | cycle2: HREADYOUT=%0b HRESP=%0b | PROTOCOL VIOLATION",
                                         $past(HREADYOUT), $past(HRESP), $sampled(HREADYOUT), $sampled(HRESP)))

  property p_no_transfer_zero_wait_okay;
    @(posedge HCLK) disable iff (HRESETn !== 1'b1)
      (HREADY === 1'b1 && !(HSEL === 1'b1 && (HTRANS === 2'b10 || HTRANS === 2'b11)))
      |=> (HREADYOUT === 1'b1 && HRESP === 1'b0);
  endproperty

  A_NO_TRANSFER_ZERO_WAIT_OKAY : assert property (p_no_transfer_zero_wait_okay)
    else `uvm_error("AHB_SVA", $sformatf("idle cycle: HREADYOUT=%0b HRESP=%0b | PROTOCOL VIOLATION",
                                         $sampled(HREADYOUT), $sampled(HRESP)))

  C_ERR_RESP : cover property (@(posedge HCLK) disable iff (HRESETn !== 1'b1)
                               (HRESP === 1'b1 && HREADYOUT === 1'b0) ##1 (HRESP === 1'b1 && HREADYOUT === 1'b1));

endinterface : ahb_master_interface

`endif
