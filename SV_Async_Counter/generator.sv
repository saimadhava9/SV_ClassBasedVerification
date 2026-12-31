class generator;
    transaction trans;
    mailbox #(transaction) gen2drv;

    function new(mailbox #(transaction) gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    task run();
        trans = new();
        trans.randomize();
        gen2drv.put(trans);
        trans.display("generated data");
    endtask

endclass