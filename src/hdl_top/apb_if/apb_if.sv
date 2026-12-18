`ifndef APB_IF_INCLUDED_
`define APB_IF_INCLUDED_

import apb_global_pkg::*;

// APB pin-level interface
interface apb_if (input pclk, input preset_n);

  logic pselx;

  logic penable;

  logic [ADDRESS_WIDTH-1:0]paddr;

  logic pwrite;

  logic [(DATA_WIDTH/8)-1:0]pstrb;

  logic [DATA_WIDTH-1:0]pwdata;

  logic pready;

  logic [DATA_WIDTH-1:0]prdata;

  logic pslverr;

  logic [2:0]pprot;

endinterface : apb_if

`endif
