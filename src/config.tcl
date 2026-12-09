set ::env(DESIGN_NAME) "tt_um_farid_adder_subtractor"
set ::env(VERILOG_FILES) [glob $::env(DESIGN_DIR)/src/project.v]

set ::env(CLOCK_PORT) "clk"
set ::env(CLOCK_NET) "clk"
set ::env(CLOCK_PERIOD) "100"

set ::env(FP_SIZING) "absolute"
set ::env(DIE_AREA) "0 0 200 200"
set ::env(CORE_AREA) "5 5 195 195"

set ::env(PL_TARGET_DENSITY) "0.55"
set ::env(GRT_ALLOW_CONGESTION) "1"
set ::env(MAGIC_DEF_LABELS) "0"
set ::env(MAGIC_WRITE_LEF_PINONLY) "1"
