`ifndef AHB2APB_BASE_TEST_INCLUDED_
`define AHB2APB_BASE_TEST_INCLUDED_

// Base test: builds configs and the environment
// All checking is done by the scoreboard (and the interface assertions), never in a test.
class ahb2apb_base_test extends uvm_test;

  // Factory registration
  `uvm_component_utils(ahb2apb_base_test)

  // Environment handle
  ahb2apb_env ahb2apb_env_h;

  // Environment configuration
  ahb2apb_env_config ahb2apb_env_cfg_h;

  // Constructor
  function new(string name = "ahb2apb_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  // Build phase
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_top.set_timeout(100us, 1);
    setup_ahb2apb_env_cfg();
    ahb2apb_env_h = ahb2apb_env::type_id::create("ahb2apb_env_h", this);
  endfunction : build_phase

  // End of elaboration phase
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction : end_of_elaboration_phase

  // Run phase
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    #100;
    phase.drop_objection(this);
  endtask : run_phase

  // Report phase
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info(get_type_name(), "Test completed", UVM_LOW)
  endfunction : report_phase

  // Drain time for the run phase, so the last transfers reach the scoreboard
  function void phase_started(uvm_phase phase);
    super.phase_started(phase);
    if (phase.get_name() == "run") begin
      phase.get_objection().set_drain_time(this, 100ns);
    end
  endfunction : phase_started

  // Environment configuration
  function void setup_ahb2apb_env_cfg();
    ahb2apb_env_cfg_h = ahb2apb_env_config::type_id::create("ahb2apb_env_cfg_h");

    ahb2apb_env_cfg_h.no_of_slaves     = NO_OF_SLAVES;
    ahb2apb_env_cfg_h.has_scoreboard   = 1;
    ahb2apb_env_cfg_h.has_virtual_seqr = 1;

    setup_ahb_master_agent_cfg();
    setup_apb_slave_agent_cfg();

    uvm_config_db #(ahb2apb_env_config)::set(this, "*", "ahb2apb_env_config", ahb2apb_env_cfg_h);
    `uvm_info(get_type_name(), $sformatf("\nAHB2APB_ENV_CONFIG\n%s", ahb2apb_env_cfg_h.sprint()), UVM_LOW)
  endfunction : setup_ahb2apb_env_cfg

  // AHB master agent configuration
  function void setup_ahb_master_agent_cfg();
    ahb2apb_env_cfg_h.ahb_master_agent_cfg_h = ahb_master_agent_config::type_id::create("ahb_master_agent_cfg_h");

    if (MASTER_AGENT_ACTIVE == 1) ahb2apb_env_cfg_h.ahb_master_agent_cfg_h.is_active = UVM_ACTIVE;
    else                          ahb2apb_env_cfg_h.ahb_master_agent_cfg_h.is_active = UVM_PASSIVE;

    ahb2apb_env_cfg_h.ahb_master_agent_cfg_h.has_coverage = 0;
  endfunction : setup_ahb_master_agent_cfg

  // APB slave agent configurations (one per slave)
  function void setup_apb_slave_agent_cfg();
    ahb2apb_env_cfg_h.apb_slave_agent_cfg_h = new[ahb2apb_env_cfg_h.no_of_slaves];

    foreach (ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i]) begin
      ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i] =
        apb_slave_agent_config::type_id::create($sformatf("apb_slave_agent_cfg_h[%0d]", i));

      ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].slave_id = i;

      if (SLAVE_AGENT_ACTIVE == 1) ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].is_active = UVM_ACTIVE;
      else                         ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].is_active = UVM_PASSIVE;

      ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].has_coverage = 1;

      ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].min_address = SLAVE_BASE_ADDRESS + (i * SLAVE_ADDRESS_RANGE);
      ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].max_address = SLAVE_BASE_ADDRESS + ((i+1) * SLAVE_ADDRESS_RANGE) - 1;

      uvm_config_db #(apb_slave_agent_config)::set(this, "*", $sformatf("apb_slave_agent_config_%0d", i),
                                                   ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i]);
      `uvm_info(get_type_name(), $sformatf("\nAPB_SLAVE_AGENT_CONFIG[%0d]\n%s", i,
                                           ahb2apb_env_cfg_h.apb_slave_agent_cfg_h[i].sprint()), UVM_LOW)
    end
  endfunction : setup_apb_slave_agent_cfg

endclass : ahb2apb_base_test

`endif
