class bu_sequence extends uvm_sequence #(bu_item);
`uvm_object_utils (bu_sequence)

bu_item item;

function new (string name = "bu_sequence");
  super.new(name);
endfunction

task body();
  `uvm_info(get_name(),$sformatf("Inside Sequence"), UVM_MEDIUM);
    

  repeat(20) begin
    req = bu_item::type_id::create("req");  
    start_item(req);
    assert(req.randomize());
    finish_item(req);
  end

  `uvm_info(get_name(), $sformatf("Inside Sequence Done"),UVM_MEDIUM);
endtask
  
endclass

