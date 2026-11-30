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
  
  function wait_state (ddr3_states ds, int actual_time, int exp_time);
    if(actual_time > exp_time)
      $info(get_name(), ("Time taken for state - " ds "is VALID | Actual_time - %0d | Exp_time - %0d", actual_time, exp_time), UVM_MEDIUM);
    else
      $error(get_name(), ("Time taken for state - " ds "is INVALID | Actual_time - %0d | Exp_time - %0d", actual_time, exp_time),UVM_MEDIUM);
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

    shortint unsigned tPW_RESET, tINIT, tPR, tMRD, tMOD, tZQinit;

    case(current_state)
    //==============================================================
    //reset assert state
    //==============================================================
      rst_assert: begin

        if(item.ddr3_controller_rstn == 0) begin
          item.o_phy_rstn == 0
          `uvm_info(get_name(), "In Reset_Assert state", UVM_LOW);
        end 
        else begin
          `uvm_error(get_name(), "In Reset_Assert state", UVM_LOW);

