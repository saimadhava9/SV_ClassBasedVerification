class driver;
    virtual counter_if dif;
    mailbox #(transaction) gen2drv;

    function new(mailbox #(transaction) gen2drv, virtual counter_if dif);
        this.gen2drv = gen2drv;
        this.dif = dif;
    endfunction

    task run();
    transaction trans;
    @(posedge dif.clk or negedge dif.reset_n);
    gen2drv.get(trans);
    dif.data_in <= trans.data_in;
    dif.load <= trans.load;
    dif.up_down <= trans.up_down;
    trans.display("driver data");
    endtask

endclass