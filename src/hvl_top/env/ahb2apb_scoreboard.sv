`ifndef AHB2APB_SCOREBOARD_INCLUDED_
`define AHB2APB_SCOREBOARD_INCLUDED_

// Scoreboard: checks AHB transfers against APB transfers
class ahb2apb_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(ahb2apb_scoreboard)

  uvm_tlm_analysis_fifo #(ahb_master_tx) ahb_master_analysis_fifo;

  uvm_tlm_analysis_fifo #(apb_slave_tx) apb_slave_analysis_fifo[];

  int ahb_tx_count;
  int apb_tx_count;
  int write_pass_count;
  int write_fail_count;
  int read_pass_count;
  int read_fail_count;
  int decerr_pass_count;
  int decerr_fail_count;
  int timeout_pass_count;
  int timeout_fail_count;
  int illegal_pass_count;
  int illegal_fail_count;

  // Environment configuration: holds the expected behaviour for the running scenario
  // (apb_timeout_expected, apb_timeout_allowed, apb_orphans_allowed, check_memory)
  ahb2apb_env_config ahb2apb_env_cfg_h;

  bit [7:0] mem_model[bit [AHB_ADDR_WIDTH-1:0]];
  int       mem_check_count;

  extern function new(string name = "ahb2apb_scoreboard", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
  extern virtual function int decode_slave(bit [AHB_ADDR_WIDTH-1:0] haddr);
  extern virtual function bit [(DATA_WIDTH/8)-1:0] expected_strb(ahb_hsize_e hsize, bit [1:0] addr_lsb);
  extern virtual function void check_write(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);
  extern virtual function void check_read(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);
  extern virtual function void check_decode_error(ahb_master_tx ahb_tx);
  extern virtual function void check_timeout(ahb_master_tx ahb_tx, int slv);
  extern virtual function bit  is_illegal(ahb_master_tx ahb_tx);
  extern virtual function void check_illegal(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);
  extern virtual function void check_phase(uvm_phase phase);
  extern virtual function void report_phase(uvm_phase phase);

endclass : ahb2apb_scoreboard


function ahb2apb_scoreboard::new(string name = "ahb2apb_scoreboard", uvm_component parent = null);
  super.new(name, parent);
  ahb_master_analysis_fifo = new("ahb_master_analysis_fifo", this);

  apb_slave_analysis_fifo = new[NO_OF_SLAVES];
  foreach(apb_slave_analysis_fifo[i]) begin
    apb_slave_analysis_fifo[i] = new($sformatf("apb_slave_analysis_fifo[%0d]", i), this);
  end
endfunction : new


function void ahb2apb_scoreboard::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (ahb2apb_env_cfg_h == null) begin
    if (!uvm_config_db #(ahb2apb_env_config)::get(this, "", "ahb2apb_env_config", ahb2apb_env_cfg_h))
      `uvm_fatal(get_type_name(), "Couldn't get the env_config from config_db")
  end
endfunction : build_phase


task ahb2apb_scoreboard::run_phase(uvm_phase phase);
  ahb_master_tx ahb_tx;
  apb_slave_tx  apb_tx;
  int           slv;

  super.run_phase(phase);

  forever begin
    ahb_master_analysis_fifo.get(ahb_tx);
    ahb_tx_count++;

    slv = decode_slave(ahb_tx.haddr);
    if (slv < 0) begin
      check_decode_error(ahb_tx);
      continue;
    end

    if (ahb2apb_env_cfg_h.apb_timeout_expected[slv]) begin
      check_timeout(ahb_tx, slv);
      continue;
    end

    if (is_illegal(ahb_tx)) begin
      if (!apb_slave_analysis_fifo[slv].try_get(apb_tx)) apb_tx = null;
      else                                               apb_tx_count++;
      check_illegal(ahb_tx, apb_tx, slv);
      continue;
    end

    if (ahb2apb_env_cfg_h.apb_timeout_allowed[slv] && apb_slave_analysis_fifo[slv].used() == 0) begin
      check_timeout(ahb_tx, slv);
      continue;
    end

    if (!apb_slave_analysis_fifo[slv].try_get(apb_tx)) begin
      `uvm_error(get_type_name(), $sformatf("AHB %s haddr=0x%0h completed but no APB transfer seen on slave[%0d]",
                                            ahb_tx.hwrite.name(), ahb_tx.haddr, slv))
      if (ahb_tx.hwrite == WRITE) write_fail_count++;
      else                        read_fail_count++;
      continue;
    end

    apb_tx_count++;

    if (ahb_tx.hwrite == WRITE) begin
      check_write(ahb_tx, apb_tx, slv);
    end
    else begin
      check_read(ahb_tx, apb_tx, slv);
    end
  end
endtask : run_phase


function int ahb2apb_scoreboard::decode_slave(bit [AHB_ADDR_WIDTH-1:0] haddr);

  if (haddr < SLAVE_BASE_ADDRESS) return -1;
  if (((haddr - SLAVE_BASE_ADDRESS) / SLAVE_ADDRESS_RANGE) >= NO_OF_SLAVES) return -1;

  return int'((haddr - SLAVE_BASE_ADDRESS) / SLAVE_ADDRESS_RANGE);

endfunction : decode_slave


function bit [(DATA_WIDTH/8)-1:0] ahb2apb_scoreboard::expected_strb(ahb_hsize_e hsize, bit [1:0] addr_lsb);

  case (hsize)
    HSIZE_BYTE     : return 4'b0001 << addr_lsb;
    HSIZE_HALFWORD : return (addr_lsb == 2'b00) ? 4'b0011 :
                            (addr_lsb == 2'b10) ? 4'b1100 : 4'b0000;
    HSIZE_WORD     : return (addr_lsb == 2'b00) ? 4'b1111 : 4'b0000;
    default        : return 4'b0000;
  endcase

endfunction : expected_strb


function void ahb2apb_scoreboard::check_write(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);

  bit [(DATA_WIDTH/8)-1:0] exp_strb;
  bit [DATA_WIDTH-1:0]     lane_mask;
  bit                      pass = 1;

  exp_strb = expected_strb(ahb_tx.hsize, ahb_tx.haddr[1:0]);

  foreach (exp_strb[b]) begin
    if (exp_strb[b]) lane_mask[b*8 +: 8] = 8'hFF;
  end

  `uvm_info(get_type_name(), $sformatf("WRITE compare slave[%0d] :\n  AHB : haddr=0x%0h hsize=%s hwdata=0x%0h hresp=%s\n  APB : paddr=0x%0h pwrite=%s pstrb=%b pwdata=0x%0h pprot=%0b pslverr=%s",
                                       slv, ahb_tx.haddr, ahb_tx.hsize.name(), ahb_tx.hwdata, ahb_tx.hresp.name(),
                                       apb_tx.paddr, apb_tx.pwrite.name(), apb_tx.pstrb, apb_tx.pwdata,
                                       apb_tx.pprot, apb_tx.pslverr.name()), UVM_LOW)

  if (apb_tx.pwrite != WRITE) begin
    `uvm_error(get_type_name(), $sformatf("PWRITE mismatch : expected WRITE, got %s", apb_tx.pwrite.name()))
    pass = 0;
  end

  if (apb_tx.paddr != ahb_tx.haddr) begin
    `uvm_error(get_type_name(), $sformatf("PADDR mismatch : expected 0x%0h, got 0x%0h", ahb_tx.haddr, apb_tx.paddr))
    pass = 0;
  end

  if (apb_tx.pstrb != exp_strb) begin
    `uvm_error(get_type_name(), $sformatf("PSTRB mismatch : expected %b, got %b", exp_strb, apb_tx.pstrb))
    pass = 0;
  end

  if ((apb_tx.pwdata & lane_mask) != (ahb_tx.hwdata & lane_mask)) begin
    `uvm_error(get_type_name(), $sformatf("PWDATA mismatch on enabled lanes (mask=0x%0h) : expected 0x%0h, got 0x%0h",
                                          lane_mask, ahb_tx.hwdata & lane_mask, apb_tx.pwdata & lane_mask))
    pass = 0;
  end

  if (apb_tx.pprot != 3'b000) begin
    `uvm_error(get_type_name(), $sformatf("PPROT mismatch : expected 000, got %b", apb_tx.pprot))
    pass = 0;
  end

  if (apb_tx.pslverr == NO_ERROR && ahb_tx.hresp != HRESP_OKAY) begin
    `uvm_error(get_type_name(), $sformatf("HRESP mismatch : PSLVERR=0 but HRESP=%s", ahb_tx.hresp.name()))
    pass = 0;
  end

  if (apb_tx.pslverr == ERROR && ahb_tx.hresp != HRESP_ERROR) begin
    `uvm_error(get_type_name(), $sformatf("HRESP mismatch : PSLVERR=1 but HRESP=%s", ahb_tx.hresp.name()))
    pass = 0;
  end

  if (ahb2apb_env_cfg_h.check_memory && ahb_tx.hresp == HRESP_OKAY) begin
    foreach (exp_strb[b]) begin
      if (exp_strb[b]) mem_model[{ahb_tx.haddr[AHB_ADDR_WIDTH-1:2], 2'b00} + b] = ahb_tx.hwdata[b*8 +: 8];
    end
  end

  if (pass) begin
    write_pass_count++;
    `uvm_info(get_type_name(), $sformatf("WRITE PASS : haddr=0x%0h slave[%0d]", ahb_tx.haddr, slv), UVM_LOW)
  end
  else begin
    write_fail_count++;
  end

endfunction : check_write


function void ahb2apb_scoreboard::check_read(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);

  bit [(DATA_WIDTH/8)-1:0] lane_strb;
  bit [DATA_WIDTH-1:0]     lane_mask;
  bit                      pass = 1;

  lane_strb = expected_strb(ahb_tx.hsize, ahb_tx.haddr[1:0]);

  foreach (lane_strb[b]) begin
    if (lane_strb[b]) lane_mask[b*8 +: 8] = 8'hFF;
  end

  `uvm_info(get_type_name(), $sformatf("READ compare slave[%0d] :\n  AHB : haddr=0x%0h hsize=%s hrdata=0x%0h hresp=%s\n  APB : paddr=0x%0h pwrite=%s pstrb=%b prdata=0x%0h pprot=%0b pslverr=%s",
                                       slv, ahb_tx.haddr, ahb_tx.hsize.name(), ahb_tx.hrdata, ahb_tx.hresp.name(),
                                       apb_tx.paddr, apb_tx.pwrite.name(), apb_tx.pstrb, apb_tx.prdata,
                                       apb_tx.pprot, apb_tx.pslverr.name()), UVM_LOW)

  if (apb_tx.pwrite != READ) begin
    `uvm_error(get_type_name(), $sformatf("PWRITE mismatch : expected READ, got %s", apb_tx.pwrite.name()))
    pass = 0;
  end

  if (apb_tx.paddr != ahb_tx.haddr) begin
    `uvm_error(get_type_name(), $sformatf("PADDR mismatch : expected 0x%0h, got 0x%0h", ahb_tx.haddr, apb_tx.paddr))
    pass = 0;
  end

  if (apb_tx.pprot != 3'b000) begin
    `uvm_error(get_type_name(), $sformatf("PPROT mismatch : expected 000, got %b", apb_tx.pprot))
    pass = 0;
  end

  if (apb_tx.pstrb != '0) begin
    `uvm_warning(get_type_name(), $sformatf("PSTRB=%b during READ haddr=0x%0h (APB4 expects PSTRB=0 for reads)",
                                            apb_tx.pstrb, ahb_tx.haddr))
  end

  if (apb_tx.pslverr == NO_ERROR) begin
    if (ahb_tx.hresp != HRESP_OKAY) begin
      `uvm_error(get_type_name(), $sformatf("HRESP mismatch : PSLVERR=0 but HRESP=%s", ahb_tx.hresp.name()))
      pass = 0;
    end

    if ((ahb_tx.hrdata & lane_mask) != (apb_tx.prdata & lane_mask)) begin
      `uvm_error(get_type_name(), $sformatf("HRDATA mismatch on enabled lanes (mask=0x%0h) : expected 0x%0h, got 0x%0h",
                                            lane_mask, apb_tx.prdata & lane_mask, ahb_tx.hrdata & lane_mask))
      pass = 0;
    end
  end
  else begin
    if (ahb_tx.hresp != HRESP_ERROR) begin
      `uvm_error(get_type_name(), $sformatf("HRESP mismatch : PSLVERR=1 but HRESP=%s", ahb_tx.hresp.name()))
      pass = 0;
    end
  end

  if (ahb2apb_env_cfg_h.check_memory && ahb_tx.hresp == HRESP_OKAY) begin
    foreach (lane_strb[b]) begin
      bit [AHB_ADDR_WIDTH-1:0] a = {ahb_tx.haddr[AHB_ADDR_WIDTH-1:2], 2'b00} + b;
      if (lane_strb[b] && mem_model.exists(a)) begin
        mem_check_count++;
        if (ahb_tx.hrdata[b*8 +: 8] != mem_model[a]) begin
          `uvm_error(get_type_name(), $sformatf("MEMORY mismatch : byte 0x%0h read 0x%02h, last written 0x%02h (READ haddr=0x%0h hsize=%s)",
                                                a, ahb_tx.hrdata[b*8 +: 8], mem_model[a], ahb_tx.haddr, ahb_tx.hsize.name()))
          pass = 0;
        end
      end
    end
  end

  if (pass) begin
    read_pass_count++;
    `uvm_info(get_type_name(), $sformatf("READ PASS : haddr=0x%0h slave[%0d] hrdata=0x%0h",
                                         ahb_tx.haddr, slv, ahb_tx.hrdata), UVM_LOW)
  end
  else begin
    read_fail_count++;
  end

endfunction : check_read


function void ahb2apb_scoreboard::check_decode_error(ahb_master_tx ahb_tx);

  bit pass = 1;

  `uvm_info(get_type_name(), $sformatf("DECODE ERROR check : %s haddr=0x%0h hsize=%s hresp=%s (unmapped address)",
                                       ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(),
                                       ahb_tx.hresp.name()), UVM_LOW)

  if (ahb_tx.hresp != HRESP_ERROR) begin
    `uvm_error(get_type_name(), $sformatf("Unmapped haddr=0x%0h : expected HRESP=ERROR, got %s",
                                          ahb_tx.haddr, ahb_tx.hresp.name()))
    pass = 0;
  end

  foreach (apb_slave_analysis_fifo[i]) begin
    if (apb_slave_analysis_fifo[i].used() != 0) begin
      `uvm_error(get_type_name(), $sformatf("Unmapped haddr=0x%0h : APB transfer seen on slave[%0d], expected none",
                                            ahb_tx.haddr, i))
      pass = 0;
    end
  end

  if (pass) begin
    decerr_pass_count++;
    `uvm_info(get_type_name(), $sformatf("DECODE ERROR PASS : haddr=0x%0h", ahb_tx.haddr), UVM_LOW)
  end
  else begin
    decerr_fail_count++;
  end

endfunction : check_decode_error


function void ahb2apb_scoreboard::check_timeout(ahb_master_tx ahb_tx, int slv);

  apb_slave_tx apb_tx;
  bit          pass = 1;

  `uvm_info(get_type_name(), $sformatf("TIMEOUT check slave[%0d] : %s haddr=0x%0h hsize=%s hresp=%s",
                                       slv, ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(),
                                       ahb_tx.hresp.name()), UVM_LOW)

  if (ahb_tx.hresp != HRESP_ERROR) begin
    `uvm_error(get_type_name(), $sformatf("APB timeout on haddr=0x%0h : expected HRESP=ERROR, got %s",
                                          ahb_tx.haddr, ahb_tx.hresp.name()))
    pass = 0;
  end

  if (apb_slave_analysis_fifo[slv].try_get(apb_tx)) begin
    `uvm_error(get_type_name(), $sformatf("APB timeout on haddr=0x%0h : APB transfer completed on slave[%0d] (paddr=0x%0h), expected it to be aborted",
                                          ahb_tx.haddr, slv, apb_tx.paddr))
    pass = 0;
  end

  if (pass) begin
    timeout_pass_count++;
    `uvm_info(get_type_name(), $sformatf("TIMEOUT PASS : haddr=0x%0h slave[%0d]", ahb_tx.haddr, slv), UVM_LOW)
  end
  else begin
    timeout_fail_count++;
  end

endfunction : check_timeout


function bit ahb2apb_scoreboard::is_illegal(ahb_master_tx ahb_tx);
  return (expected_strb(ahb_tx.hsize, ahb_tx.haddr[1:0]) == '0);
endfunction : is_illegal

function void ahb2apb_scoreboard::check_illegal(ahb_master_tx ahb_tx, apb_slave_tx apb_tx, int slv);

  bit pass = 1;

  `uvm_info(get_type_name(), $sformatf("ILLEGAL transfer check slave[%0d] : %s haddr=0x%0h hsize=%s hresp=%s  APB : %s",
                                       slv, ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(), ahb_tx.hresp.name(),
                                       (apb_tx == null) ? "no transfer" :
                                       $sformatf("paddr=0x%0h pwrite=%s pstrb=%b pslverr=%s", apb_tx.paddr,
                                                 apb_tx.pwrite.name(), apb_tx.pstrb, apb_tx.pslverr.name())), UVM_LOW)

  if (apb_tx == null) begin
    if (ahb_tx.hresp != HRESP_ERROR) begin
      `uvm_error(get_type_name(), $sformatf("Illegal %s haddr=0x%0h hsize=%s was dropped (no APB transfer) but answered HRESP=%s",
                                            ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(), ahb_tx.hresp.name()))
      pass = 0;
    end
  end
  else begin
    if (apb_tx.paddr != ahb_tx.haddr) begin
      `uvm_error(get_type_name(), $sformatf("PADDR mismatch : expected 0x%0h, got 0x%0h", ahb_tx.haddr, apb_tx.paddr))
      pass = 0;
    end

    if (apb_tx.pwrite != ahb_tx.hwrite) begin
      `uvm_error(get_type_name(), $sformatf("PWRITE mismatch : expected %s, got %s", ahb_tx.hwrite.name(), apb_tx.pwrite.name()))
      pass = 0;
    end

    if (apb_tx.pstrb != '0) begin
      `uvm_error(get_type_name(), $sformatf("Illegal %s haddr=0x%0h hsize=%s forwarded with PSTRB=%b : bytes would be written, expected 0000",
                                            ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(), apb_tx.pstrb))
      pass = 0;
    end

    if (ahb_tx.hresp == HRESP_OKAY) begin
      `uvm_warning(get_type_name(), $sformatf("Illegal %s haddr=0x%0h hsize=%s forwarded to APB (PSTRB=%b) and answered OKAY : the master is not told that nothing was transferred",
                                              ahb_tx.hwrite.name(), ahb_tx.haddr, ahb_tx.hsize.name(), apb_tx.pstrb))
    end
  end

  if (pass) begin
    illegal_pass_count++;
    `uvm_info(get_type_name(), $sformatf("ILLEGAL PASS : haddr=0x%0h hsize=%s slave[%0d] hresp=%s",
                                         ahb_tx.haddr, ahb_tx.hsize.name(), slv, ahb_tx.hresp.name()), UVM_LOW)
  end
  else begin
    illegal_fail_count++;
  end

endfunction : check_illegal


function void ahb2apb_scoreboard::check_phase(uvm_phase phase);

  int unsigned apb_orphans_allowed = ahb2apb_env_cfg_h.apb_orphans_allowed;

  super.check_phase(phase);

  `uvm_info(get_type_name(), $sformatf("apb_timeout_expected = %b apb_timeout_allowed = %b apb_orphans_allowed = %0d check_memory = %0d (bit i = slave[i])",
                                       ahb2apb_env_cfg_h.apb_timeout_expected, ahb2apb_env_cfg_h.apb_timeout_allowed,
                                       apb_orphans_allowed, ahb2apb_env_cfg_h.check_memory), UVM_LOW)

  if (ahb_master_analysis_fifo.used() != 0) begin
    `uvm_error(get_type_name(), $sformatf("%0d AHB transfer(s) left unchecked", ahb_master_analysis_fifo.used()))
  end

  foreach (apb_slave_analysis_fifo[i]) begin
    if (apb_slave_analysis_fifo[i].used() != 0) begin
      if (apb_slave_analysis_fifo[i].used() <= apb_orphans_allowed) begin
        `uvm_info(get_type_name(), $sformatf("%0d APB transfer(s) on slave[%0d] with no matching AHB transfer (allowed: aborted by reset)",
                                             apb_slave_analysis_fifo[i].used(), i), UVM_LOW)
        apb_orphans_allowed -= apb_slave_analysis_fifo[i].used();
      end
      else begin
        `uvm_error(get_type_name(), $sformatf("%0d APB transfer(s) on slave[%0d] with no matching AHB transfer",
                                              apb_slave_analysis_fifo[i].used(), i))
      end
    end
  end

  if (ahb_tx_count == 0) begin
    `uvm_error(get_type_name(), "No AHB transfer reached the scoreboard")
  end

endfunction : check_phase


function void ahb2apb_scoreboard::report_phase(uvm_phase phase);

  super.report_phase(phase);

  `uvm_info(get_type_name(), $sformatf("\n---------------- SCOREBOARD ----------------\n AHB transfers  : %0d\n APB transfers  : %0d\n WRITE pass     : %0d\n WRITE fail     : %0d\n READ pass      : %0d\n READ fail      : %0d\n DECERR pass    : %0d\n DECERR fail    : %0d\n TIMEOUT pass   : %0d\n TIMEOUT fail   : %0d\n ILLEGAL pass   : %0d\n ILLEGAL fail   : %0d\n MEMORY bytes checked : %0d\n--------------------------------------------",
                                       ahb_tx_count, apb_tx_count, write_pass_count, write_fail_count,
                                       read_pass_count, read_fail_count, decerr_pass_count, decerr_fail_count,
                                       timeout_pass_count, timeout_fail_count,
                                       illegal_pass_count, illegal_fail_count, mem_check_count), UVM_LOW)

endfunction : report_phase

`endif
