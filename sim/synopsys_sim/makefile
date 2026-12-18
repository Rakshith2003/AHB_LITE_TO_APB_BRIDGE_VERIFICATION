# ================================================================
# AHB2APB Verification Makefile (Synopsys VCS)
# Run from: sim/synopsys_sim/
# ================================================================

.DEFAULT_GOAL := usage
SHELL := /bin/bash

# ------------------------------------------------
# User-overridable variables (command line wins)
#   e.g.  make simulate test=my_test uvm_verbosity=UVM_HIGH
# ------------------------------------------------
test          ?= ahb2apb_byte_write_test
uvm_verbosity ?= UVM_LOW
test_folder   ?= $(test)
seed          ?= random
plusargs      ?=
UVM_VER       ?= uvm-1.2
FILELIST      ?= ../apb_compile.f
COMPILE_LOG   ?= compile.log
COV_DIR       ?= simv.vdb
COV_METRICS   ?= line+cond+fsm+tgl+branch+assert

# ------------------------------------------------
# VCS compile options
# ------------------------------------------------
VCS_CMD = vcs -full64 -sverilog +v2k \
          -debug_access+all \
          +define+FSDB \
          -ntb_opts $(UVM_VER) \
          +warn=noOBSV2G \
          +error+100 \
          +memcbk \
          -override_timescale=1ns/1ps \
          -cm $(COV_METRICS) \
          -cm_dir $(COV_DIR)

# Runtime seed: "random" => ntb_random_seed_automatic, else fixed number
ifeq ($(seed),random)
SEED_OPT = +ntb_random_seed_automatic
else
SEED_OPT = +ntb_random_seed=$(seed)
endif

.PHONY: all compile simulate cov wave clean usage \
        compile_war_err simulate_war_err

# ================================================================
# ALL
# ================================================================
all:
	@$(MAKE) clean
	@$(MAKE) compile
	@$(MAKE) simulate test=$(test) uvm_verbosity=$(uvm_verbosity) seed=$(seed)

# ================================================================
# COMPILE
# ================================================================
compile:
	@echo "================ COMPILATION ================"
	$(VCS_CMD) -f $(FILELIST) -l $(COMPILE_LOG)
	@echo "Compilation completed."
	@$(MAKE) --no-print-directory compile_war_err

# ================================================================
# SIMULATE
# ================================================================
simulate:
	@test -x ./simv || { echo "ERROR: simv not found. Run 'make compile' first."; exit 1; }
	@echo "================ SIMULATION ================="
	@echo "Test Name   : $(test)"
	@echo "Test Folder : $(test_folder)"
	@echo "Verbosity   : $(uvm_verbosity)"
	@echo "Seed        : $(seed)"
	@echo "Plusargs    : $(plusargs)"
	@mkdir -p $(test_folder)
	cd $(test_folder) && ../simv \
		+UVM_TESTNAME=$(test) \
		+UVM_VERBOSITY=$(uvm_verbosity) \
		$(SEED_OPT) \
		$(plusargs) \
		-cm $(COV_METRICS) \
		-cm_dir ../$(COV_DIR) \
		-cm_name $(test) \
		-l $(test).log
	@$(MAKE) --no-print-directory simulate_war_err

# ================================================================
# COVERAGE
# ================================================================
cov:
	@mkdir -p $(test_folder)/urgReport
	urg -full64 -dir $(COV_DIR) -report $(test_folder)/urgReport
	@echo "Coverage report: firefox $(test_folder)/urgReport/dashboard.html &"

# ================================================================
# WAVEFORM
# hdl_top.sv writes wave.fsdb when compiled with +define+FSDB.
# Needs VERDI_HOME set and verdi on PATH.
# ================================================================
wave:
	@test -f $(test_folder)/wave.fsdb || { echo "ERROR: $(test_folder)/wave.fsdb not found. Run 'make compile' and 'make simulate test=$(test)' first."; exit 1; }
	cd $(test_folder) && verdi -ssf wave.fsdb &

# ================================================================
# REPORTS  (grep failures must not fail the build => || true)
# ================================================================
compile_war_err:
	@echo "---------------- Compilation Report ----------------"
	@echo "Warnings:"; grep -E "^Warning" $(COMPILE_LOG) || true
	@echo "Errors:";   grep -E "^Error"   $(COMPILE_LOG) || true
	@echo "Log file: $(COMPILE_LOG)"
	@echo "----------------------------------------------------"

simulate_war_err:
	@echo "---------------- Simulation Report -----------------"
	@echo "Test Name     : $(test)"
	@echo "UVM_FATAL:";   grep -E "^UVM_FATAL"   $(test_folder)/$(test).log || true
	@echo "UVM_ERROR:";   grep -E "^UVM_ERROR"   $(test_folder)/$(test).log || true
	@echo "UVM_WARNING:"; grep -E "^UVM_WARNING" $(test_folder)/$(test).log || true
	@echo "Log      : less -R $(test_folder)/$(test).log"
	@echo "Waveform : make wave test=$(test)"
	@echo "Coverage : make cov test=$(test)"
	@echo "----------------------------------------------------"

# ================================================================
# CLEAN
# ================================================================
clean:
	@echo "Cleaning simulation files..."
	rm -rf csrc simv simv.daidir $(COV_DIR) ucli.key vc_hdrs.h \
	       verdiLog novas.* nWaveLog vfastLog work mylib lib \
	       *.vpd *.vcd *.fsdb *.log *.key *.bak *.vstf .restart* \
	       urgReport DVEfiles via.rc
	@# remove per-test output folders
	@for d in */ ; do \
		[ -f "$$d/$${d%/}.log" ] && rm -rf "$$d"; \
	done || true
	@echo "Clean completed."

# ================================================================
# USAGE
# ================================================================
usage:
	@echo "================================================================"
	@echo "                  AHB2APB Bridge Verification"
	@echo "================================================================"
	@echo "  make compile                          Compile testbench"
	@echo "  make simulate                         Run default test ($(test))"
	@echo "  make simulate test=<name>             Run a specific test"
	@echo "  make simulate test=<name> uvm_verbosity=UVM_HIGH seed=1234"
	@echo "  make all test=<name>                  Clean + compile + simulate"
	@echo "  make wave test=<name>                 Open waveform in Verdi"
	@echo "  make cov test=<name>                  Generate coverage report"
	@echo "  make clean                            Remove generated files"
	@echo "================================================================"
