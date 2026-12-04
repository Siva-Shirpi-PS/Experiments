interface bu_inf #(
    			LANES    = 8,
    			DQ_BITS  = 8,
    			BA_BITS  = 3,
    			ROW_BITS = 16,
    			CMD_LEN  = 26
  			  )
  (
    logic        ddr3_controller_clk,
    logic        ddr3_controller_rstn,
    
    logic        ddr3_memory_clk,
    logic        ddr3_memory_dqs_clk_90,
    
    logic [7:0]  i_phy_iserdes_dqs,
    logic [63:0] i_phy_iserdes_dq,
    logic [7:0]  i_phy_iserdes_data_valid,
    logic [63:0] i_phy_iserdes_bitslip_ref,
    
    logic        o_phy_rstn,
    logic        o_phy_cke_en,
    
    logic [25:0] o_phy_cmd,
    logic [7:0]  o_phy_toggle_dq,
    logic [63:0] o_phy_oserdes_dq,
    logic [7:0]  o_phy_odelay,
    logic [7:0]  o_phy_bitslip_reference,
    logic [7:0]  o_phy_idelay,
    
    logic [7:0]  all_lanes_locked,
    logic		     calibration_error,
    logic 		   calibration_done
  );
  
  clocking bu_drv_cb @(posedge clk);
    default input #1 output #1;
    
    output ddr3_controller_clk, ddr3_controller_rstn, ddr3_memory_clk, ddr3_memory_dqs_clk_90, i_phy_iserdes_dqs, i_phy_iserdes_dq, i_phy_iserdes_data_valid, i_phy_iserdes_bitslip_ref;
    input o_phy_rstn, o_phy_cke_en, o_phy_cmd, o_phy_toggle_dqs, o_phy_oserdes_dq, o_phy_odelay, o_phy_bitslip_reference, o_phy_idelay, all_lanes_locked, calibration_error, calibration_done;
  endclocking

  clocking bu_mon_cb @(posedge clk);
    default input #1 output #1;

    input ddr3_controller_clk, ddr3_controller_rstn, ddr3_memory_clk, ddr3_memory_dqs_clk_90, i_phy_iserdes_dqs, i_phy_iserdes_dq, i_phy_iserdes_data_valid, i_phy_iserdes_bitslip_ref, o_phy_rstn, o_phy_cke_en, o_phy_cmd, o_phy_toggle_dqs, o_phy_oserdes_dq, o_phy_odelay, o_phy_bitslip_reference, o_phy_idelay, all_lanes_locked, calibration_error, calibration_done;
  endclocking

  modport BU_DRV (clocking bu_drv_cb);
  modport BU_MON (clocking bu_mon_cb);

  endinterface
