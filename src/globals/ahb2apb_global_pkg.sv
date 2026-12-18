`ifndef AHB2APB_GLOBAL_PKG_INCLUDED_
`define AHB2APB_GLOBAL_PKG_INCLUDED_

// Global parameters and enums for the AHB-Lite master side and the bridge
package ahb2apb_global_pkg;

  parameter int AHB_ADDR_WIDTH = 32;

  parameter int AHB_DATA_WIDTH = 32;

  parameter int BRIDGE_N_SLAVES = 8;

  parameter int BRIDGE_TIMEOUT_CYCLES = 16;

  typedef enum logic [1:0] {
    HTRANS_IDLE   = 2'b00,
    HTRANS_BUSY   = 2'b01,
    HTRANS_NONSEQ = 2'b10,
    HTRANS_SEQ    = 2'b11
  } ahb_htrans_e;

  typedef enum logic [2:0] {
    HSIZE_BYTE     = 3'b000,
    HSIZE_HALFWORD = 3'b001,
    HSIZE_WORD     = 3'b010,
    HSIZE_DWORD    = 3'b011,
    HSIZE_4WORD    = 3'b100,
    HSIZE_8WORD    = 3'b101,
    HSIZE_16WORD   = 3'b110,
    HSIZE_32WORD   = 3'b111
  } ahb_hsize_e;

  typedef enum logic [2:0] {
    HBURST_SINGLE = 3'b000,
    HBURST_INCR   = 3'b001,
    HBURST_WRAP4  = 3'b010,
    HBURST_INCR4  = 3'b011,
    HBURST_WRAP8  = 3'b100,
    HBURST_INCR8  = 3'b101,
    HBURST_WRAP16 = 3'b110,
    HBURST_INCR16 = 3'b111
  } ahb_hburst_e;

  typedef enum logic {
    HRESP_OKAY  = 1'b0,
    HRESP_ERROR = 1'b1
  } ahb_hresp_e;

endpackage : ahb2apb_global_pkg

`endif
