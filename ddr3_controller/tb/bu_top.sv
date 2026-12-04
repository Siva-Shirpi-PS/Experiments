`timescale 1ns/1ps

`define  CLK_PRD           2.857  // 350 MHz , input clock frequency

module verif_top;

        // UVM package
        import uvm_pkg::*;
        `include "uvm_macros.svh"
        
		// TB package
        import pkg::*;

        // input clock_generation ------------------------------------------------------------------------------
        logic tb_clk    = 1'b0;
		// time period - random 
		// duty cycle - 40 % - 60 %
        always #(`CLK_PRD/2)        tb_clk = ~tb_clk;   // 50 % duty cycle
   
        // interface instance
        interface_tb interface_inst(tb_clk);
       
        int temp_value = 10;
        // UVM_test ---------------------------------------------------------------------------------------
        initial begin
                uvm_config_db#(virtual interface_tb)::set(uvm_root::get(),"*","INTERFACE_INST_DB", interface_inst);
				
                temp_value = 20;
                uvm_config_db#(int)::set(uvm_root::get(),"*","TEMP_INT_CHECK", temp_value);

				run_test();// start point - UVM   this is a task, coded inside UVM library
				// run_test("test_name");
				// or Commandline +UViMTESTNAME=test_slasseigviiclkname
        end

        // wave_dump ----------------------------------------------------------------------------------------
        initial begin 
                `ifdef  WAVE
                        $recordfile("rate_limiter.trn"); // cadence . 
                        $recordvars;
						// questasim: dumpvars;
                `endif
        end

        

        //  RTL instance ---------------------------------------------------------------------------------------
        rate_limiter DUT (
		                    // inputs
                            .clk		(interface_inst.clk),
							.reset		(interface_inst.reset),
							.ref_signal	(interface_inst.ref_signal),
							.step_size	(interface_inst.step_size),
							// output   
							.signal_out	(interface_inst.signal_out)
                     		        );  
        
endmodule
