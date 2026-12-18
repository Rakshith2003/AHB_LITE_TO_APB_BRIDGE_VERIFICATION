`ifndef AHB2APB_RESET_IF_INCLUDED_
`define AHB2APB_RESET_IF_INCLUDED_

// Lets a test assert HRESETn/PRESETn mid-simulation
interface ahb2apb_reset_if (input bit hclk, input bit pclk);

  bit hreset_req;
  bit preset_req;

  logic apb_access;

  task automatic pulse_hreset(int unsigned cycles);
    @(posedge hclk);
    hreset_req = 1'b1;
    repeat (cycles) @(posedge hclk);
    hreset_req = 1'b0;
  endtask

  task automatic pulse_preset(int unsigned cycles);
    @(posedge pclk);
    preset_req = 1'b1;
    repeat (cycles) @(posedge pclk);
    preset_req = 1'b0;
  endtask

  task automatic wait_apb_access(int unsigned extra);
    wait (apb_access === 1'b1);
    repeat (extra) @(posedge pclk);
  endtask

endinterface : ahb2apb_reset_if

`endif
