class driver;
    virtual counter_if.drv dif;
    mailbox #(transaction) gen2drv;


    function new(mailbox #(transaction) gen2drv, virtual counter_if.drv dif);
        this.gen2drv = gen2drv;
        this.dif = dif;
    endfunction

    task run();
    transaction trans;
    gen2drv.get(trans);
    dif.driver_d.data_in <= trans.data_in;
    dif.driver_d.load <= trans.load;
    dif.driver_d.up_down <= trans.up_down;
    dif.driver_d.reset_n <= trans.reset_n;
    trans.display("driver data");
    endtask

endclass