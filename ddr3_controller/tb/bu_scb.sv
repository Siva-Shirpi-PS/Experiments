//===============================================================
//
//===============================================================

class bu_scb extends uvm_scoreboard;
  `uvm_component_utils(bu_scb)

  //ddr3 timing and state parameters from this package
  import ddr3_timing_pkg::*;

  uvm_analysis_imp #(bu_item, bu_scb) scb_port;

  typedef enum logic [3:0]
  {
      rst_assert,
      rst_wait,
      cke_enable,
      precharge_all,
      mrs2,
      mrs3,
      mrs1,
      mrs0,
      zqcl,
      b_train1,
      b_train2,
      calib_err,
      calib_done
  } ddr3_states;

//===============================================================
//class level variables
//===============================================================

  ddr3_states  current_state;
  time         start_time;
  logic [25:0] prev_cmd;

  function new (string name = "bu_scb", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    scb_port = new("scb_port", this);
  endfunction

//===============================================================
//function to determine wrong fsm order
//===============================================================

  function void wrong_order (ddr3_states exp_state, [25:0] cmd_got);
    `uvm_error(get_name(), $sformatf("FSM order INVLAID | Exp -> %s | cmd got -> %0d", exp_state.name(), cmd_got));
  endfunction

//===============================================================
//function to determine the state transition timing
//===============================================================
  
  function void wait_state (ddr3_states ds, int actual_time, int exp_time);
    if(actual_time > exp_time)
      `uvm_info(get_name(), $sformatf("Time taken for state -  %s is VALID | Actual_time - %0d | Exp_time - %0d", ds.name(), actual_time, exp_time), UVM_MEDIUM);
    else
      `uvm_error(get_name(), $sformatf("Time taken for state - %s is INVALID | Actual_time - %0d | Exp_time - %0d", ds.name(), actual_time, exp_time));
  endfunction

//===============================================================
//function to keep the state and its start time in check
//===============================================================
  
  function void move_to(ddr3_states ds, time t);
    current_state = ds;
    start_time    = t;
  endfunction

//===============================================================
//function to check o_phy_cmd values from each state
//===============================================================
  
  function void check_cmd (string name, actual [25:0], expected [25:0]);
    logic [25:0] diff;
    diff = actual ^ expected;
    if(actual === expected)
      `uvm_info(get_name(),$sformatf("%s - o_phy_cmd VALID - %0b",name, actual), UVM_MEDIUM);
    else
      `uvm_error(get_name(),$sformatf("%s - o_phy_cmd INVALID - %0b | Expected - %0b | Difference - %0b", name, actual, expected, diff));
  endfunction

  //=============================================================
  // WRITE function
  //=============================================================

  function void write(input bu_item scb_item);

    cmd_changed = (prev_cmd !== scb_item.o_phy_cmd);
    cmd         = scb_item.o_phy_cmd [25:22];
    mr_sel      = scb_item.o_phy_cmd [20:18];

    
    case(current_state)

    //============================================================
    //IDLE state
    //============================================================
      idle: begin

          if(scb_item.o_phy_rstn == 0) begin
            move_to(rst_assert, scb_item.timestamp);
          `uvm_info(get_name(), $sformatf("Reset_Assert state SUCCESS"), UVM_LOW);
        end
        end

    //============================================================
    //reset assert state - 1
    //============================================================
      rst_assert: begin

          if(scb_item.o_phy_rstn == 1) begin
            wait_state(rst_assert, scb_item.timestamp - start_time, exp_tPW_RESET);
            move_to(rst_wait, scb_item.timestamp);
          `uvm_info(get_name(), $sformatf("Reset_Wait state SUCCESS"), UVM_LOW);
        end
        end
        
    //============================================================
    //RESET_WAIT state - 2
    //============================================================
      rst_wait: begin

          if(scb_item.o_phy_cke_en == 1) begin
            wait_state(rst_wait, scb_item.timestamp - start_time, exp_tINIT);
            move_to(cke_enable, scb_item.timestamp);
          `uvm_info(get_name(), $sformatf("Reset_Wait state SUCCESS"), UVM_LOW);
        end
        end

    //============================================================
    //CKE_ENABLE state -3 
    //============================================================
      
      cke_enable: begin

          if(cmd_changed && cmd === CMD_PRE) begin
            move_to(precharge_all, scb_item.timestamp);
            check_cmd("PRECHARGE_ALL", scb_item.o_phy_cmd, 26'b0010_1_000_0000_0100_0000_0000_10); 
          `uvm_info(get_name(), $sformatf("CKE_ENABLE state SUCCESS"), UVM_LOW); 
            end
          else if(cmd_changed && cmd !== CMD_PRE) begin
            wrong_order(precharge_all, scb_item.o_phy_cmd);
            end
        end

    //==============================================================
    //PRECHARGE_ALL state - 4
    //==============================================================
      
      precharge_all: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR2) begin
          wait_state(precharge_all, scb_item.timestamp - t_state_start, exp_tPR);
          move_to(mrs2, scb_item.timestamp);
          check_cmd("MRS2", scb_item.o_phy_cmd, 26'b0000_1_010_00000_00_1_0000_000_010); 
          `uvm_info(get_name(), "MRS2 state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd !== CMD_MRS && mr_sel !== SEL_MR2) begin
          wrong_order(mrs2, scb_item.o_phy_cmd);
        end
      end
    //==============================================================
    //MRS2_CMD state - 5
    //==============================================================
      
      mrs2: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR3) begin
          wait_state(mrs2, scb_item.timestamp - t_state_start, exp_tMRD);
          move_to(mrs3, scb_item.timestamp);
          check_cmd("MRS3", scb_item.o_phy_cmd, 26'b0000_1_011_0_0000_0000_0000_0_00_10); 
          `uvm_info(get_name(), "MRS3 state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd !== CMD_MRS && mr_sel !== SEL_MR3) begin
          wrong_order(mrs3, scb_item.o_phy_cmd);
        end
      end

    //==============================================================
    //MRS3_CMD state - 6
    //==============================================================
      
      mrs3: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR1) begin
          wait_state(mrs3, scb_item.timestamp - t_state_start, exp_tMRD);
          move_to(mrs1, scb_item.timestamp);
          check_cmd("MRS1", scb_item.o_phy_cmd, 26'b0000_1_001_000000_10_0_1_00000_0_10); 
          `uvm_info(get_name(), "MRS1 state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd!== CMD_MRS && mr_sel !== SEL_MR1) begin
          wrong_order(mrs1, scb_item.o_phy_cmd);
        end
      end
          
    //==============================================================
    //MRS3_CMD state - 7
    //==============================================================
      
      mrs1: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR0) begin
          wait_state(mrs1, scb_item.timestamp - t_state_start, exp_tMRD);
          move_to(mrs0, scb_item.timestamp);
          check_cmd("MRS0", scb_item.o_phy_cmd, 26'b0000_1_000_000_0000_1_0_010_0_0_00_10); 
          `uvm_info(get_name(), "MRS0 state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd !== CMD_MRS && mr_sel !== SEL_MR0) begin
          wrong_order(mrs0, scb_item.o_phy_cmd);
        end
      end
    //==============================================================
    //MRS0_CMD state - 8
    //==============================================================
      
      mrs0: begin
        if (cmd_changed && cmd === CMD_ZQCL) begin
          wait_state(mrs0, scb_item.timestamp - t_state_start, exp_tMOD);
          move_to(zqcl, scb_item.timestamp);
          check_cmd("ZQCL", scb_item.o_phy_cmd, 26'b0110_1_000_0_0000_0000_0000_000_10); 
          `uvm_info(get_name(), "ZQCL_CALIB state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd !== CMD_ZQCL) begin
          wrong_order(zqcl, scb_item.o_phy_cmd);
        end
      end
    //=============================================================
    //ZQCL_CALIB state - 9
    //=============================================================

      zqcl: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR3) begin
          wait_state(zqcl, scb_item.timestamp - t_state_start, exp_tZQinit);
          move_to(b_train1, scb_item.timestamp);
          check_cmd("BITSLIP_TRAIN_1", scb_item.o_phy_cmd, 26'b0110_1_000_0_0000_0000_0000_000_10); 
          `uvm_info(get_name(), "BITSLIP_DQS_TRAIN_1 state SUCCESS", UVM_LOW)
        end
        else if (cmd_changed && cmd !== CMD_MRS && mr_sel !== SEL_MR3) begin
          wrong_order(b_train1, scb_item.o_phy_cmd);
        end
      end
    //=============================================================
    //BITSLIP_DQS_TRAIN_1 state - 10
    //=============================================================

      b_train1: begin
        if (cmd_changed && cmd === CMD_MRS && mr_sel === SEL_MR1) begin
          if (scb_item.all_lanes_locked === 8'hff) begin
            `uvm_info(get_name(), "All lanes locked before write levelling", UVM_LOW)
          end
          else begin
            `uvm_error(get_name(), $sformatf("Left read alignment with all_lanes_locked = %b", scb_item.all_lanes_locked))
          end
          move_to(b_train2, scb_item.timestamp);
          check_cmd("BITSLIP_TRAIN_2", scb_item.o_phy_cmd, 26'b0000_1_001_000000_10_0_1_00000_0_10); 
          `uvm_info(get_name(), "BITSLIP_DQS_TRAIN_2 state SUCCESS", UVM_LOW)
        end
      end

      //=============================================================
      //BITSLIP_DQS_TRAIN_1 state - 10
      //=============================================================

      b_train2: begin
        if (scb_item.calibration_done === 1'b1) begin
          if (scb_item.calibration_error === 1'b0) begin
            `uvm_info(get_name(), "DONE_CALIB state SUCCESS", UVM_LOW)
          end
          else begin
            `uvm_error(get_name(), "calibration_done and calibration_error are both high")
          end
          move_to(calib_done, scb_item.timestamp);
        end
      end

      calib_err, calib_done: begin
        if (scb_item.o_phy_rstn === 1'b0) begin
          move_to(rst_assert, scb_item.timestamp);
          `uvm_info(get_name(), "New reset seen, scoreboard restarted", UVM_LOW)
        end
      end

    endcase

    prev_cmd = scb_item.o_phy_cmd;
  endfunction

endclass
