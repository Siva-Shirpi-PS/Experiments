class bu_driver extends uvm_driver #(bu_item);
  `uvm_component_utils(bu_driver)

  virtual bu_inf vif;
  bu_item drv_item;

  function new(string name = "bu_driver", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db #(virtual bu_inf)::get(this,"","vif",vif))
      `uvm_fatal(get_name(), "Interface not found")
  endfunction

task run_phase (uvm_phase phase);
  super.run_phase(phase);

//drive reset and inputs to zero during reset
    //@(vif.bu_drv_cb);
  vif.bu_drv_cb.ddr3_controller_rstn       <= 0;    //active_low reset
  vif.bu_drv_cb.i_phy_iserdes_dqs          <= 0;
  vif.bu_drv_cb.i_phy_iserdes_dq           <= 0;
  vif.bu_drv_cb.i_phy_iserdes_data_valid   <= 0;
  vif.bu_drv_cb.i_phy_iserdes_bitslip_ref  <= 0;
  $strobe("reset %0d", vif.bu_drv_cb.ddr3_controller_rstn);

  repeat(2) @(vif.bu_drv_cb);
  vif.bu_drv_cb.rst <= 1;
  repeat(2) @(vif.bu_drv_cb);
  $display("reset (active low) %0d -- de-asserted", vif.bu_drv_cb.rst);

  `uvm_info(get_name(), $sformatf("Inside Driver, Run phase Starts"), UVM_LOW)

  forever begin
    int wait_var = $urandom_range(10,65);
    @(vif.bu_drv_cb);
    seq_item_port.get_next_item(drv_item);
    vif.bu_drv_cb.i_phy_iserdes_dqs         <= drv_item.i_phy_iserdes_dqs;
    vif.bu_drv_cb.i_phy_iserdes_dq          <= drv_item.i_phy_iserdes_dq;
    vif.bu_drv_cb.i_phy_iserdes_data_valid  <= drv_item.i_phy_iserdes_data_valid;
    vif.bu_drv_cb.i_phy_iserdes_bitslip_ref <= drv_item.i_phy_iserdes_bitslip_ref;

    //repeat (wait_var) @(vif.bu_drv_cb);
    //@(vif.bu_drv_cb);
    
    seq_item_port.item_done();
    //$display("DRV %0d, %0d", vif.step_size, vif.bu_drv_cb.data_in);
  end
  `uvm_info(get_name(),$sformatf("Inside Driver, run phase Finish"), UVM_LOW)
endtask
endclass
