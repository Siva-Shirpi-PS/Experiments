class bu_item extends uvm_sequence_item;
  `uvm_object_utils(bu_item)

  function new(string name = "bu_item");
    super.new(name);
  endfunction
       logic        rst_n;
       time         timestamp;
  rand logic [7:0]  i_phy_iserdes_dqs;
  rand logic [63:0] i_phy_iserdes_dq;
  rand logic [7:0]  i_phy_iserdes_data_valid;
  rand logic [63:0] i_phy_iserdes_bitslip_ref;

       logic        o_phy_rstn;
       logic        o_phy_cke_en;
    
       logic [25:0] o_phy_cmd;
       logic [7:0]  o_phy_toggle_dq;
       logic [63:0] o_phy_oserdes_dq;
       logic [7:0]  o_phy_odelay;
       logic [7:0]  o_phy_bitslip_reference;
       logic [7:0]  o_phy_idelay;
    
       logic [7:0]  all_lanes_locked;
       logic		    calibration_error;
       logic 		    calibration_done;



endclass
