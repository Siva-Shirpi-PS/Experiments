package ddr3_timing_pkg;

timeunit 1ns;
timeprecision 1ps;

  parameter time exp_tPW_RESET       = 200  us;
  parameter time exp_tINIT           = 500  us;
  parameter time exp_tPR             = 10   ns;
  parameter time exp_tMRD            = 10   ns;
  parameter time exp_tMOD            = 30   ns;
  parameter time exp_tZQinit         = 1.28 us;

  parameter [3:0] logic CMD_PRE  = 4'b0010;
  parameter [3:0] logic CMD_MRS  = 4'b0000;
  parameter [3:0] logic CMD_ZQC  = 4'b0110;
  parameter [3:0] logic CMD_RD   = 4'b0101;
  
  parameter [2:0] logic SEL_MR2  = 3'b010;
  parameter [2:0] logic SEL_MR3  = 3'b011;
  parameter [2:0] logic SEL_MR1  = 3'b001;
  parameter [2:0] logic SEL_MR0  = 3'b000;

endpackage
