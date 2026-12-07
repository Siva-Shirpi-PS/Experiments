class slew_driver_tb extends uvm_driver #(slew_item_tb);
  `uvm_component_utils(slew_driver_tb)

  virtual slew_if vif;
  slew_item_tb dr_item;

  function new(string name = "slew_driver_tb", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db #(virtual slew_if)::get(this,"","vif",vif))
      `uvm_fatal(get_name(), "Interface not found")
  endfunction

task run_phase (uvm_phase phase);
  super.run_phase(phase);

//drive reset and inputs to zero during reset
    //@(vif.slew_drv_cb);
  vif.slew_drv_cb.rst <= 1;
  vif.slew_drv_cb.step_size <= 0;
  vif.slew_drv_cb.data_in <= 0;
  $strobe("reset %0d", vif.slew_drv_cb.rst);

  repeat(2) @(vif.slew_drv_cb);
  vif.slew_drv_cb.rst <= 0;
  repeat(2) @(vif.slew_drv_cb);
  $display("reset %0d", vif.slew_drv_cb.rst);

  `uvm_info(get_name(), $sformatf("Inside Driver, Run phase Starts"), UVM_LOW)

  forever begin
    int wait_var = $urandom_range(10,65);
    //@(vif.slew_drv_cb);
    seq_item_port.get_next_item(dr_item);
    $display("item size: %0d", dr_item.step_size);
    vif.slew_drv_cb.step_size <= dr_item.step_size;
    vif.slew_drv_cb.data_in   <= dr_item.data_in;

    //repeat (wait_var) @(vif.slew_drv_cb);
    wait(vif.slew_drv_cb.data_out == dr_item.data_in)
    //@(vif.slew_drv_cb);
    
    seq_item_port.item_done();
    $display("DRV %0d, %0d", vif.step_size, vif.slew_drv_cb.data_in);
  end
  `uvm_info(get_name(),$sformatf("Inside Driver, run phase Finish"), UVM_LOW)
endtask
endclass

