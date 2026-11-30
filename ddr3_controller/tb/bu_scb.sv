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

    if(item.ddr3_controller_rstn == 0) begin
      if((item.o_phy_rstn == 0)
        wait_state(
    end
    else begin

