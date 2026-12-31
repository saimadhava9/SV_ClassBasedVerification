`include "test.sv"
`include "interface.sv"
`include "adder.sv"
module testbench;

    add_if aif();
    test t1(aif);
    adder dut (
        .a(aif.a),
        .b(aif.b),
        .c_in(aif.c),
        .sum(aif.sum),
        .carry(aif.carry));

    initial 
    begin
        $dumpfile("wave.vcd");
        $dumpvars(0, testbench);

    end
endmodule