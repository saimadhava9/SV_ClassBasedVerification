class generator;
    mailbox gen2drv;

    function new(mailbox gen2drv);
        this.gen2drv = gen2drv;
    endfunction

    task run();
		begin
            transaction trans;
            trans = new();
            trans.randomize();
            trans.display(" data from Generator");
            gen2drv.put(trans);
        end
    endtask
endclass