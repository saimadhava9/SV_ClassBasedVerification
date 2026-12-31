class monitor;
    virtual counter_if vif;
    mailbox #(transaction) mon2sb;


    function new(mailbox #(transaction) mon2sb, virtual counter_if vif);
        this.mon2sb = mon2sb;
        this.vif = vif;
    endfunction

    task run();
    transaction trans;
    @(posedge vif.clk);
    trans = new();
    trans.data_out = vif.data_out;
    trans.data_in = vif.data_in;
    trans.load = vif.load;
    trans.up_down = vif.up_down;
    trans.reset_n = vif.reset_n;
    mon2sb.put(trans);
    trans.display("monitor data");
    endtask

endclass