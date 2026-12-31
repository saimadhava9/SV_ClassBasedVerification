`include "interface.sv"
`include "test.sv"
//`include "design.sv
module testbench;
    bit clk;
  	bit reset_n;
  counter_if vif(clk, reset_n);
    test tb(vif);
    counter dut (.clock(clk),
                .reset_n(vif.reset_n),
                .up_down(vif.up_down),
                .load(vif.load),
                .data_in(vif.data_in),
                .data_out(vif.data_out));

    initial
    begin
        forever
        begin
            #5 clk = ~clk;
        end
    end

    initial begin
    reset_n = 1'd0;
    $dumpfile("dump.vcd");
    $dumpvars(0, testbench);
	#10;
    reset_n = 1'd1;
    #1242;
    reset_n = 1'd0;
	#37;
    reset_n = 1'd1;
    end
endmodule