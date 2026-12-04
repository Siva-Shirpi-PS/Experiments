package ddr3_timing_pkg;
  timeunit 1ns;
  timeprecision 1ps;

  parameter time exp_tPW_RESET = 200us;
  parameter time exp_tINIT     = 500us;
  parameter time exp_tPR       = 10ns;
  parameter time exp_tMRD      = 10ns;
  parameter time exp_tMOD      = 30ns;
  parameter time exp_tZQinit   = 1.28us;

  parameter logic [3:0] CMD_MRS  = 4'b0000;
  parameter logic [3:0] CMD_PRE  = 4'b0010;
  parameter logic [3:0] CMD_RD   = 4'b0101;
  parameter logic [3:0] CMD_ZQCL = 4'b0110;

  parameter logic [2:0] SEL_MR0 = 3'b000;
  parameter logic [2:0] SEL_MR1 = 3'b001;
  parameter logic [2:0] SEL_MR2 = 3'b010;
  parameter logic [2:0] SEL_MR3 = 3'b011;
endpackage

