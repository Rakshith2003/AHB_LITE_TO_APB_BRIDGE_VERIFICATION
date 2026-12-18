`ifndef HDL_TOP_INCLUDED
`define HDL_TOP_INCLUDED

// HDL top: AHB master interface -> AHB2APB bridge (DUT) -> APB slave BFMs
module hdl_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import apb_global_pkg::*;
  import ahb2apb_global_pkg::*;

  initial begin
    `uvm_info("HDL_TOP","HDL_TOP",UVM_LOW);
  end

  bit hclk;
  bit pclk;
  bit por_hreset_n;
  bit por_preset_n;
  wire hreset_n;
  wire preset_n;

  ahb2apb_reset_if rst_if(hclk, pclk);

  assign hreset_n = por_hreset_n & ~rst_if.hreset_req;
  assign preset_n = por_preset_n & ~rst_if.preset_req;

  initial begin
    uvm_config_db #(virtual ahb2apb_reset_if)::set(null, "*", "rst_vif", rst_if);
  end

  real hclk_period_ns = 10.0;
  real pclk_period_ns = 20.0;
  real pclk_phase_ns  = 0.0;

  initial begin
    void'($value$plusargs("HCLK_PERIOD_NS=%f", hclk_period_ns));
    void'($value$plusargs("PCLK_PERIOD_NS=%f", pclk_period_ns));
    void'($value$plusargs("PCLK_PHASE_NS=%f",  pclk_phase_ns));
    `uvm_info("HDL_TOP", $sformatf("HCLK period = %0.3f ns, PCLK period = %0.3f ns, PCLK phase = %0.3f ns",
                                   hclk_period_ns, pclk_period_ns, pclk_phase_ns), UVM_LOW)
  end

  initial begin
    hclk = 1'b0;
    #0;
    forever #(hclk_period_ns / 2.0) hclk = !hclk;
  end

  initial begin
    pclk = 1'b0;
    #0;
    #(pclk_phase_ns);
    forever #(pclk_period_ns / 2.0) pclk = !pclk;
  end

  initial begin
    por_hreset_n = 1'b1;
    #15 por_hreset_n = 1'b0;
    repeat(2) @(posedge hclk);
    por_hreset_n = 1'b1;
  end

  initial begin
    por_preset_n = 1'b1;
    #15 por_preset_n = 1'b0;
    repeat(1) @(posedge pclk);
    por_preset_n = 1'b1;
  end

  initial begin
  `ifdef FSDB
    $fsdbDumpfile("wave.fsdb");
    $fsdbDumpvars(0,hdl_top);
    $fsdbDumpSVA;
  `else
    $dumpfile("waveform.vcd");
    $dumpvars(0,hdl_top);
  `endif
  end

  ahb_master_interface ahb_intf(hclk);

  assign ahb_intf.HRESETn = hreset_n;

  assign ahb_intf.HREADY  = ahb_intf.HREADYOUT;

  initial begin
    uvm_config_db #(virtual ahb_master_interface)::set(null, "*", "vif", ahb_intf);
  end

  apb_if intf_s[NO_OF_SLAVES](pclk, preset_n);

  initial begin
    if (NO_OF_SLAVES < 1 || NO_OF_SLAVES > BRIDGE_N_SLAVES) begin
      $fatal(1, "NO_OF_SLAVES=%0d is invalid, it must be in the range 1 to BRIDGE_N_SLAVES(%0d)",
             NO_OF_SLAVES, BRIDGE_N_SLAVES);
    end
  end

  wire [ADDRESS_WIDTH-1:0]    dut_paddr;
  wire [BRIDGE_N_SLAVES-1:0]  dut_psel;
  wire                        dut_penable;
  wire                        dut_pwrite;
  wire [DATA_WIDTH-1:0]       dut_pwdata;
  wire [(DATA_WIDTH/8)-1:0]   dut_pstrb;
  wire [2:0]                  dut_pprot;

  assign dut_pprot = 3'b000;
  logic [DATA_WIDTH-1:0]      dut_prdata;
  logic                       dut_pready;
  logic                       dut_pslverr;

  logic [NO_OF_SLAVES-1:0]    slv_pready;
  logic [NO_OF_SLAVES-1:0]    slv_pslverr;
  logic [DATA_WIDTH-1:0]      slv_prdata [NO_OF_SLAVES];

  top #(
    .DATA_WIDTH     (DATA_WIDTH),
    .ADDR_WIDTH     (ADDRESS_WIDTH),
    .N_SLAVES       (BRIDGE_N_SLAVES),
    .TIMEOUT_CYCLES (BRIDGE_TIMEOUT_CYCLES)
  ) ahb2apb_bridge_dut (
    .HCLK      (hclk),
    .HRESETn   (hreset_n),
    .HSEL      (ahb_intf.HSEL),
    .HADDR     (ahb_intf.HADDR),
    .HTRANS    (ahb_intf.HTRANS),
    .HWRITE    (ahb_intf.HWRITE),
    .HSIZE     (ahb_intf.HSIZE),
    .HBURST    (ahb_intf.HBURST),
    .HWDATA    (ahb_intf.HWDATA),
    .HREADY    (ahb_intf.HREADY),
    .HREADYOUT (ahb_intf.HREADYOUT),
    .HRDATA    (ahb_intf.HRDATA),
    .HRESP     (ahb_intf.HRESP),

    .PCLK      (pclk),
    .PRESETn   (preset_n),
    .PADDR     (dut_paddr),
    .PSEL      (dut_psel),
    .PENABLE   (dut_penable),
    .PWRITE    (dut_pwrite),
    .PWDATA    (dut_pwdata),
    .PSTRB     (dut_pstrb),
    .PRDATA    (dut_prdata),
    .PREADY    (dut_pready),
    .PSLVERR   (dut_pslverr)
  );

  assign rst_if.apb_access = (|dut_psel) & dut_penable;

  apb_protocol_checker #(
    .N_SLAVES    (BRIDGE_N_SLAVES),
    .ADDR_WIDTH  (ADDRESS_WIDTH),
    .DATA_WIDTH  (DATA_WIDTH),
    .SLAVE_BASE  (SLAVE_BASE_ADDRESS),
    .SLAVE_RANGE (SLAVE_ADDRESS_RANGE)
  ) apb_checker (
    .pclk     (pclk),
    .preset_n (preset_n),
    .psel     (dut_psel),
    .penable  (dut_penable),
    .paddr    (dut_paddr),
    .pwrite   (dut_pwrite),
    .pwdata   (dut_pwdata),
    .pstrb    (dut_pstrb),
    .pprot    (dut_pprot),
    .pready   (dut_pready)
  );

  genvar i;
  generate
    for (i=0; i < NO_OF_SLAVES; i++) begin : apb_slave_conn
      assign intf_s[i].pselx   = dut_psel[i];
      assign intf_s[i].penable = dut_penable;
      assign intf_s[i].paddr   = dut_paddr;
      assign intf_s[i].pwrite  = dut_pwrite;
      assign intf_s[i].pstrb   = dut_pstrb;
      assign intf_s[i].pwdata  = dut_pwdata;
      assign intf_s[i].pprot   = dut_pprot;

      assign slv_pready[i]  = intf_s[i].pready;
      assign slv_pslverr[i] = intf_s[i].pslverr;
      assign slv_prdata[i]  = intf_s[i].prdata;
    end
  endgenerate

  always_comb begin
    dut_pready  = 1'b0;
    dut_prdata  = '0;
    dut_pslverr = 1'b0;
    for (int s = 0; s < NO_OF_SLAVES; s++) begin
      if (dut_psel[s] === 1'b1) begin
        dut_pready  = slv_pready[s];
        dut_prdata  = slv_prdata[s];
        dut_pslverr = slv_pslverr[s];
      end
    end
  end

  generate
    for (i=0; i < NO_OF_SLAVES; i++) begin : apb_slave_agent_bfm
      apb_slave_agent_bfm #(.SLAVE_ID(i)) apb_slave_agent_bfm_h(intf_s[i]);
    end
  endgenerate

endmodule : hdl_top

`endif
