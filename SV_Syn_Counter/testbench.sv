`include "interface.sv"
`include "test.sv"
//`include "design.sv
module testbench;
    bit clk;
    counter_if vif(clk);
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
    $dumpfile("dump.vcd");
    $dumpvars(0, testbench);
    end
endmodule