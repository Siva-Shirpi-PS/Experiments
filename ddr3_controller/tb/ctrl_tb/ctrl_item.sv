class ctrl_item extends uvm_sequence_item;
  `uvm_object_utils(ctrl_item)

  function new(string name = "ctrl_item");
    super.new(name);
  endfunction
  
 
  //inputs from PHY interface
    // logic [7:0]         i_phy_iserdes_dqs,
    // logic [63:0]        i_phy_iserdes_dq,
    // logic [7:0]              i_phy_iserdes_data_valid,
  
  //AXI input signals 
  //write address channel
    rand logic                     axi_awvalid,
    rand logic [31:0]              axi_awaddr,   // constraint for the boundary and byte addressing
    rand logic [3:0]               axi_awlen,
    rand logic [2:0]               axi_awsize,   
    rand logic [1:0]               axi_awburst,  // constraint for inc burst
    rand logic [2:0]               axi_awprot,

  //write data channel
    rand logic                     axi_wvalid,
    rand logic [63:0]              axi_wdata,
    rand logic [3:0]               axi_wstrb,
         logic                     axi_wlast,

  //write response channel
    rand logic                     axi_bready,

  //read address channel
    rand logic                     axi_arvalid,
    rand logic [31:0]              axi_araddr,
    rand logic [3:0]               axi_arlen,
    rand logic [2:0]               axi_arsize,
    rand logic [1:0]               axi_arburst,
    rand logic [2:0]               axi_arprot,

  //read data channel
    rand logic                     axi_arready,
  
  //====================================================
  //output signals:
  //====================================================

  //AXI side:
  //Write address channel
    logic                     axi_awready,

  //Write data channel
    logic                     axi_wready,

  //Write response channel
    logic                     axi_bvalid,
    logic [1:0]               axi_bresp,

  //Read Address channel
    logic                     axi_arready,

  //Read Data channel
    logic                     axi_rvalid,
    logic [1:0]               axi_rresp,
    logic [63:0]              axi_rdata,
    logic                     axi_rlast,
  
  //from PHY
    logic                     o_phy_cmd_valid,
    logic [25:0]              o_phy_cmd,

    logic [7:0]               o_phy_toggle_dqs,
    logic [7:0]               o_phy_oserdes_data_valid,
    logic [63:0]              o_phy_oserdes_dq,
    logic [7:0]               o_phy_oserdes_dqm

endclass
