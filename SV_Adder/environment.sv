`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboad.sv"

class environment;
    driver drv;
    monitor mon;
    scoreboard sb;
    generator gen;
    mailbox gen2drv;
    mailbox mon2sb;
    virtual add_if aif;

    function new(virtual add_if aif);
        this.aif = aif;
        gen2drv = new();
        mon2sb = new();
        gen = new(gen2drv);
        drv = new(gen2drv, aif);
        mon = new(mon2sb, aif);
        sb = new(mon2sb);
    endfunction

    task run();
        repeat (50) begin
            gen.run();
            drv.run();
            mon.run();
            sb.run();
        end
    endtask
endclass