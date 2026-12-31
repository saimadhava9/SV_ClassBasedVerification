`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboad.sv"

class environment;
    mailbox #(transaction) gen2drv;
    mailbox #(transaction) mon2sb;
    virtual counter_if vif;
    generator gen;
    driver drv;
    monitor mon;
    scoreboard sb;
    
  

    function new(virtual counter_if vif);
        this.vif = vif;
        gen2drv = new();
        mon2sb = new();
        gen = new(gen2drv);
        drv = new(gen2drv, vif);
        mon = new(mon2sb, vif);
        sb = new(mon2sb);
    endfunction

    task run();
      repeat(150)
        fork
            gen.run();
            drv.run();
            mon.run();
            sb.run();
        join
        sb.finish();
    endtask
endclass