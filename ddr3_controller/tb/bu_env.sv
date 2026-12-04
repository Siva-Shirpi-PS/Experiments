class bu_env extends uvm_env;
  `uvm_component_utils(bu_env)

  bu_agent agent_inst;
  bu_scb   scb_inst;
  //bu_coverage coverage_func_inst;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent_inst 			= bu_agent::type_id::create("agent_inst", this);
    scb_inst 			  = bu_scb::type_id::create("scb_inst", this);
    //coverage_func_inst 	= coverage_func::type_id::create("coverage_func_inst", this);
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    agent_inst.monitor_inst.port_con1.connect(scb_inst.scb_port);
    //agent_inst.monitor_inst.port_con2.connect(sb_inst.sb_port_con2);
    //agent_inst.monitor_inst.port_con1.connect(coverage_func_inst.analysis_export); // monitor to coverage
	
  endfunction

endclass
