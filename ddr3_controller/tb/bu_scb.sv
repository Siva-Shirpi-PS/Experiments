class bu_scb extends uvm_scoreboard;
  `uvm_component_utils(bu_scb)

  uvm_analysis_imp #(bu_item, bu_scb) scb_port;

  function new (string name = "bu_scb", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    scb_port = new("scb_port", this);
  endfunction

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

  ddr3_states current_state, next_state;

  //===============================================================
  // Compare actual and expected time
  //===============================================================
  
  function void wait_state (ddr3_states ds, int actual_time, int exp_time);
    if(actual_time > exp_time)
      `uvm_info(get_name(), $sformatf("Time taken for state -  %s is VALID | Actual_time - %0d | Exp_time - %0d", ds.name(), actual_time, exp_time), UVM_MEDIUM);
    else
      `uvm_error(get_name(), $sformatf("Time taken for state - %s is INVALID | Actual_time - %0d | Exp_time - %0d", ds.name(), actual_time, exp_time),UVM_MEDIUM);
  endfunction

  //===============================================================
  // WRITE function
  //===============================================================

  function void write(input bu_item item);
    bit exp_o_phy_rstn;
    bit exp_o_phy_cke_en;

    int exp_o_phy_cmd;
    int exp_o_phy_toggle_dqs;
    int exp_o_phy_oserdes_dq;
    int exp_o_phy_odelay;
    int exp_o_phy_bitslip_reference;
    int exp_o_phy_idelay;
    int exp_all_lanes_locked;
    int exp_calibration_error;
    int exp_calibration_done;

    int unsigned temp_RST, tPW_RESET, tINIT, tPR, tMRD, tMOD, tZQinit;

    case(current_state)
    //==============================================================
    //reset assert state - 1
    //==============================================================
      rst_assert: begin

        if(item.ddr3_controller_rstn == 0) begin
          if(item.o_phy_rstn == 0)
          `uvm_info(get_name(), $sformatf("Reset_Assert state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("Reset_Assert state FAILED"), UVM_LOW);
        end

          temp_RST = $time;
        end
        
    //==============================================================
    //RESET_WAIT state - 2
    //==============================================================
      rst_wait: begin

          if(item.o_phy_rstn == 1)
          `uvm_info(get_name(), $sformatf("Reset_Wait state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("Reset_Wait state FAILED"), UVM_LOW);
        end

          tPW_RESET = $time - temp_RST;
          wait_state(rst_wait, tPW_RESET, ddr3_timing_pkg::exp_tPW_RESET);
        end

    //==============================================================
    //CKE_ENABLE state -3 
    //==============================================================
      
      cke_enable: begin

          if(item.o_phy_cke_en == 1)
          `uvm_info(get_name(), $sformatf("CKE_ENABLE state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("CKE_ENABLE state FAILED"), UVM_LOW);
        end

          tINIT = $time - tPW_RESET;
          wait_state(cke_enable, tINIT, ddr3_timing_pkg::exp_tINIT);
        end

    //==============================================================
    //PRECHARGE_ALL state - 4
    //==============================================================
      
      precharge_all: begin

          if(item.o_phy_cmd == {0010,1,000,0000,0100,0000,0000,10})
          `uvm_info(get_name(), $sformatf("PRECHARGE_ALL state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("PRECHARGE_ALL state FAILED"), UVM_LOW);
        end

          tPR = $time - tINIT;
          wait_state(precharge_all, tPR, ddr3_timing_pkg::exp_tPR);
        end

    //==============================================================
    //MRS2_CMD state - 5
    //==============================================================
      
      mrs2_cmd: begin

          if(item.o_phy_cmd == {0000,1,010,00000,00,0,0000,000,10})
          `uvm_info(get_name(), $sformatf("MRS2 state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("MRS2 state FAILED"), UVM_LOW);
        end

          tMRD2 = $time - tPR;
          wait_state(mrs2_cmd, tMRD2, ddr3_timing_pkg::exp_tMRD);
        end

    //==============================================================
    //MRS3_CMD state - 6
    //==============================================================
      
      mrs3_cmd: begin

          if(item.o_phy_cmd == {0000,1,011,0000000000000,0,00,10})
          `uvm_info(get_name(), $sformatf("MRS3 state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("MRS3 state FAILED"), UVM_LOW);
        end

          tMRD3 = $time - tMRD2;
          wait_state(mrs3_cmd, tMRD3, ddr3_timing_pkg::exp_tMRD);
        end
    
    //==============================================================
    //MRS3_CMD state - 7
    //==============================================================
      
      mrs1_cmd: begin

          if(item.o_phy_cmd == {0000,1,001,000000,10,0,1,00000,0,10})
          `uvm_info(get_name(), $sformatf("MRS1 state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("MRS1 state FAILED"), UVM_LOW);
        end

          tMRD1 = $time - tMRD3;
          wait_state(mrs1_cmd, tMRD1, ddr3_timing_pkg::exp_tMRD);
        end

    //==============================================================
    //MRS0_CMD state - 8
    //==============================================================
      
      mrs0_cmd: begin

          if(item.o_phy_cmd == {0000,1,000,000_0000,1,0,010,0,0,00,10})
          `uvm_info(get_name(), $sformatf("MRS0 state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("MRS0 state FAILED"), UVM_LOW);
        end

          tMRD0 = $time - tMRD1;
          wait_state(mrs0_cmd, tMRD0, ddr3_timing_pkg::exp_tMRD);
        end

    //=============================================================
    //ZQCL_CALIB state - 9
    //=============================================================

      zqcl_calib: begin

          if(item.o_phy_cmd == {0110,1,000,0,0000_0000_0000_000,10})
          `uvm_info(get_name(), $sformatf("ZQCL_CALIB state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("ZQCL_CALIB state FAILED"), UVM_LOW);
        end

          tMOD = $time - tMRD0;
          wait_state(zqcl_calib, tMOD, ddr3_timing_pkg::exp_tMOD);
        end

    //=============================================================
    //BITSLIP_DQS_TRAIN_1 state - 10
    //=============================================================

      b_train1: begin

          if(item.o_phy_cmd == {0101,1,000,0000_0000_0000_0000,10})
          `uvm_info(get_name(), $sformatf("BITSLIP_TRAIN_1 state SUCCESS"), UVM_LOW); 
          else
          `uvm_error(get_name(), $Sformatf("BITSLIP_TRAIN_1 state FAILED"), UVM_LOW);
        end

          tMOD = $time - tMRD0;
          wait_state(zqcl_calib, tMOD, ddr3_timing_pkg::exp_tMOD);
        end


