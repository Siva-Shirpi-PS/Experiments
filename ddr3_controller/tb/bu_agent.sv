class bu_agent extends uvm_agent;
  `uvm_component_utils(bu_agent)

bu_sequencer  seqr_inst;
bu_driver     drv_inst;
bu_monitor    mon_inst;

function new(string name = "bu_agent_tb", uvm_component parent);
  super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
  super.build_phase(phase);

  seqr_inst = bu_sequencer::type_id::create("seqr_inst", this);
  drv_inst  = bu_driver::type_id::create("drv_inst", this);
  mon_inst  = bu_monitor::type_id::create("mon_inst", this);
endfunction

function void connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  drv_inst.seq_item_port.connect(seqr_inst.seq_item_export);
endfunction

endclass
