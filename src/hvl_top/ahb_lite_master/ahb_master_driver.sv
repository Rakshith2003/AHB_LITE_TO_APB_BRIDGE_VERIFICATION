`ifndef AHB_MASTER_DRIVER_INCLUDED_
`define AHB_MASTER_DRIVER_INCLUDED_

// AHB-Lite master driver with pipelined address/data phases
class ahb_master_driver extends uvm_driver #(ahb_master_tx);

  `uvm_component_utils(ahb_master_driver)

  virtual ahb_master_interface vif;

  extern function new(string name = "ahb_master_driver", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
  extern virtual task drive_idle();
  extern virtual task wait_for_reset();
  extern virtual task wait_for_hready();
  extern virtual task drive_pipeline(ahb_master_tx first);
  extern virtual function void drive_address_phase(ahb_master_tx tx);
  extern virtual function void drive_idle_address_phase();
  extern virtual function void complete_data_phase(ahb_master_tx tx);

endclass : ahb_master_driver


function ahb_master_driver::new(string name = "ahb_master_driver", uvm_component parent = null);
  super.new(name, parent);
endfunction : new


function void ahb_master_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(virtual ahb_master_interface)::get(this, "", "vif", vif))
    `uvm_fatal("AHB_DRV", "Virtual interface not set")

endfunction : build_phase


task ahb_master_driver::run_phase(uvm_phase phase);

  vif.HSEL   <= 1'b0;
  vif.HADDR  <= '0;
  vif.HTRANS <= HTRANS_IDLE;
  vif.HWRITE <= 1'b0;
  vif.HSIZE  <= HSIZE_BYTE;
  vif.HBURST <= HBURST_SINGLE;
  vif.HWDATA <= '0;

  wait_for_reset();

  forever begin
    seq_item_port.get_next_item(req);
    drive_pipeline(req);
  end

endtask : run_phase


task ahb_master_driver::wait_for_reset();

  wait(vif.HRESETn === 1'b0);
  `uvm_info("AHB_DRV", "HRESETn asserted", UVM_HIGH)

  wait(vif.HRESETn === 1'b1);
  `uvm_info("AHB_DRV", "HRESETn de-asserted", UVM_HIGH)

  drive_idle();

endtask : wait_for_reset


task ahb_master_driver::drive_idle();

  @(vif.driver_cb);
  drive_idle_address_phase();

endtask : drive_idle


task ahb_master_driver::wait_for_hready();

  while (vif.driver_cb.HREADY !== 1'b1) begin
    @(vif.driver_cb);
  end

endtask : wait_for_hready


function void ahb_master_driver::drive_address_phase(ahb_master_tx tx);

  `uvm_info("AHB_DRV", $sformatf("Driving AHB transfer : %s haddr=0x%0h hsize=%s hwdata=0x%0h%s%s",
                                 tx.hwrite.name(), tx.haddr, tx.hsize.name(), tx.hwdata,
                                 tx.b2b ? " (b2b)" : "",
                                 (tx.hsel && tx.htrans inside {HTRANS_NONSEQ, HTRANS_SEQ}) ? "" :
                                 $sformatf(" [HSEL=%0b HTRANS=%s]", tx.hsel, tx.htrans.name())), UVM_LOW)
  `uvm_info("AHB_DRV", $sformatf("Driving AHB transfer :\n%s", tx.sprint()), UVM_HIGH)

  vif.driver_cb.HSEL   <= tx.hsel;
  vif.driver_cb.HADDR  <= tx.haddr;
  vif.driver_cb.HTRANS <= tx.htrans;
  vif.driver_cb.HWRITE <= tx.hwrite;
  vif.driver_cb.HSIZE  <= tx.hsize;
  vif.driver_cb.HBURST <= tx.hburst;

endfunction : drive_address_phase


function void ahb_master_driver::drive_idle_address_phase();

  vif.driver_cb.HSEL   <= 1'b0;
  vif.driver_cb.HTRANS <= HTRANS_IDLE;

endfunction : drive_idle_address_phase


function void ahb_master_driver::complete_data_phase(ahb_master_tx tx);

  tx.hresp = ahb_hresp_e'(vif.driver_cb.HRESP);

  if (tx.hwrite == READ) begin
    tx.hrdata = vif.driver_cb.HRDATA;
  end

  if (tx.hresp == HRESP_ERROR) begin
    `uvm_info("AHB_DRV", $sformatf("ERROR response for %s at haddr=0x%0h",
                                   tx.hwrite.name(), tx.haddr), UVM_MEDIUM)
  end

  `uvm_info("AHB_DRV", $sformatf("AHB transfer done : %s haddr=0x%0h hsize=%s hwdata=0x%0h hrdata=0x%0h hresp=%s",
                                 tx.hwrite.name(), tx.haddr, tx.hsize.name(), tx.hwdata,
                                 tx.hrdata, tx.hresp.name()), UVM_LOW)

  tx.done_e.trigger();

  if (!tx.b2b) begin
    seq_item_port.item_done();
  end

endfunction : complete_data_phase


task ahb_master_driver::drive_pipeline(ahb_master_tx first);

  ahb_master_tx addr_tx = first;
  ahb_master_tx data_tx = null;

  @(vif.driver_cb);
  drive_address_phase(addr_tx);

  forever begin
    wait_for_hready();

    if (data_tx != null) begin
      complete_data_phase(data_tx);
    end

    if (addr_tx.b2b) begin
      seq_item_port.item_done();
    end

    data_tx = addr_tx;
    addr_tx = null;

    @(vif.driver_cb);

    if (data_tx.hwrite == WRITE) begin
      vif.driver_cb.HWDATA <= data_tx.hwdata;
    end

    if (data_tx.b2b) begin
      seq_item_port.try_next_item(addr_tx);
    end

    if (addr_tx != null) begin
      drive_address_phase(addr_tx);
    end
    else begin
      drive_idle_address_phase();
      wait_for_hready();
      complete_data_phase(data_tx);
      return;
    end
  end

endtask : drive_pipeline

`endif
