`ifndef AHB_MASTER_MONITOR_INCLUDED_
`define AHB_MASTER_MONITOR_INCLUDED_

// AHB-Lite master monitor: samples completed transfers
class ahb_master_monitor extends uvm_monitor;

  `uvm_component_utils(ahb_master_monitor)

  virtual ahb_master_interface vif;

  uvm_analysis_port #(ahb_master_tx) ahb_master_analysis_port;

  int no_of_transfers;

  extern function new(string name = "ahb_master_monitor", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
  extern virtual function bit address_phase_valid();
  extern virtual function void capture_address_phase(ref ahb_master_tx tx);
  extern virtual function void capture_data_phase(ref ahb_master_tx tx);
  extern virtual function void report_phase(uvm_phase phase);

endclass : ahb_master_monitor


function ahb_master_monitor::new(string name = "ahb_master_monitor", uvm_component parent = null);
  super.new(name, parent);
  ahb_master_analysis_port = new("ahb_master_analysis_port", this);
endfunction : new


function void ahb_master_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(virtual ahb_master_interface)::get(this, "", "vif", vif))
    `uvm_fatal("AHB_MON", "Virtual interface not set")

endfunction : build_phase


task ahb_master_monitor::run_phase(uvm_phase phase);

  ahb_master_tx data_phase_tx;
  bit           hresp_err_in_wait;

  forever begin
    @(vif.monitor_cb);

    if (vif.monitor_cb.HRESETn !== 1'b1) begin
      if (data_phase_tx != null) begin
        `uvm_info("AHB_MON", $sformatf("Reset during data phase, dropping transfer haddr=0x%0h",
                                       data_phase_tx.haddr), UVM_MEDIUM)
      end
      data_phase_tx = null;
      hresp_err_in_wait = 0;
      continue;
    end

    if (data_phase_tx != null && vif.monitor_cb.HREADY === 1'b0 && vif.monitor_cb.HRESP === 1'b1) begin
      hresp_err_in_wait = 1;
    end

    if (data_phase_tx != null && vif.monitor_cb.HREADY === 1'b1) begin
      capture_data_phase(data_phase_tx);

      if (hresp_err_in_wait && data_phase_tx.hresp == HRESP_OKAY) begin
        `uvm_error("AHB_MON", $sformatf("%s haddr=0x%0h | wait state: HREADYOUT=0 HRESP=1 | last cycle: HREADYOUT=1 HRESP=0 | PROTOCOL VIOLATION",
                                        data_phase_tx.hwrite.name(), data_phase_tx.haddr))
      end
      hresp_err_in_wait = 0;

      `uvm_info("AHB_MON", $sformatf("AHB transfer observed : %s haddr=0x%0h hsize=%s hwdata=0x%0h hrdata=0x%0h hresp=%s",
                                     data_phase_tx.hwrite.name(), data_phase_tx.haddr,
                                     data_phase_tx.hsize.name(), data_phase_tx.hwdata,
                                     data_phase_tx.hrdata, data_phase_tx.hresp.name()), UVM_LOW)

      `uvm_info("AHB_MON", $sformatf("\n%s", data_phase_tx.sprint()), UVM_HIGH)

      ahb_master_analysis_port.write(data_phase_tx);
      no_of_transfers++;
      data_phase_tx = null;
    end

    if (address_phase_valid()) begin
      data_phase_tx = ahb_master_tx::type_id::create("ahb_mon_tx");
      capture_address_phase(data_phase_tx);
    end
  end

endtask : run_phase


function bit ahb_master_monitor::address_phase_valid();

  return (vif.monitor_cb.HSEL   === 1'b1) &&
         (vif.monitor_cb.HREADY === 1'b1) &&
         (vif.monitor_cb.HTRANS === HTRANS_NONSEQ || vif.monitor_cb.HTRANS === HTRANS_SEQ);

endfunction : address_phase_valid


function void ahb_master_monitor::capture_address_phase(ref ahb_master_tx tx);

  tx.haddr  = vif.monitor_cb.HADDR;
  tx.hwrite = tx_type_e'(vif.monitor_cb.HWRITE);
  tx.hsize  = ahb_hsize_e'(vif.monitor_cb.HSIZE);
  tx.hburst = ahb_hburst_e'(vif.monitor_cb.HBURST);
  tx.htrans = ahb_htrans_e'(vif.monitor_cb.HTRANS);

endfunction : capture_address_phase


function void ahb_master_monitor::capture_data_phase(ref ahb_master_tx tx);

  if (tx.hwrite == WRITE) begin
    tx.hwdata = vif.monitor_cb.HWDATA;
  end
  else begin
    tx.hrdata = vif.monitor_cb.HRDATA;
  end

  tx.hresp = ahb_hresp_e'(vif.monitor_cb.HRESP);

endfunction : capture_data_phase


function void ahb_master_monitor::report_phase(uvm_phase phase);

  super.report_phase(phase);

  `uvm_info("AHB_MON", $sformatf("Number of AHB transfers observed = %0d", no_of_transfers), UVM_LOW)

endfunction : report_phase

`endif
