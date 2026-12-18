//-------------------------------------------------------
// AHB2APB bridge verification - compile filelist
// Paths are relative to sim/<tool>_sim/
//-------------------------------------------------------

// Include directories
+incdir+../../src/globals/
+incdir+../../src/hvl_top/ahb_lite_master/
+incdir+../../src/hvl_top/slave/
+incdir+../../src/hvl_top/env/
+incdir+../../src/hvl_top/env/virtual_sequencer/
+incdir+../../src/hvl_top/test/sequences/ahb_lite_master_sequences/
+incdir+../../src/hvl_top/test/sequences/apb_slave_sequences/
+incdir+../../src/hvl_top/test/virtual_sequences/
+incdir+../../src/hvl_top/test/ahb2apb_test/
+incdir+../../rtl_design/

// Global packages
../../src/globals/apb_global_pkg.sv
../../src/globals/ahb2apb_global_pkg.sv

// Agent packages
../../src/hvl_top/ahb_lite_master/ahb_master_pkg.sv
../../src/hvl_top/slave/apb_slave_pkg.sv

// Sequence packages
../../src/hvl_top/test/sequences/ahb_lite_master_sequences/ahb_master_seq_pkg.sv
../../src/hvl_top/test/sequences/apb_slave_sequences/apb_slave_seq_pkg.sv

// Env, virtual sequence and test packages
../../src/hvl_top/env/ahb2apb_env_pkg.sv
../../src/hvl_top/test/virtual_sequences/ahb2apb_virtual_seq_pkg.sv
../../src/hvl_top/test/ahb2apb_test/ahb2apb_test_pkg.sv

// Interfaces and BFMs
../../src/hdl_top/ahb_if.sv
../../src/hdl_top/ahb2apb_reset_if.sv
../../src/hdl_top/apb_protocol_checker.sv
../../src/hdl_top/apb_if/apb_if.sv
../../src/hdl_top/slave_agent_bfm/apb_slave_driver_bfm.sv
../../src/hdl_top/slave_agent_bfm/apb_slave_monitor_bfm.sv
../../src/hdl_top/slave_agent_bfm/apb_slave_agent_bfm.sv

// DUT : AHB-Lite to APB bridge
../../rtl_design/AHB_CAPTURE.v
../../rtl_design/CDC_REQUEST.v
../../rtl_design/APB_FSM.v
../../rtl_design/RESPONSE_ERROR_MAPPER.v
../../rtl_design/TIMEOUT_MONITOR.v
../../rtl_design/address_decoder.v
../../rtl_design/top.v

// Tops
../../src/hdl_top/hdl_top.sv
../../src/hvl_top/hvl_top.sv
