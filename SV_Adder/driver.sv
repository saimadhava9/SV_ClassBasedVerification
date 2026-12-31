class driver;
    mailbox  gen2drv;
    virtual add_if aif;

    function new(mailbox gen2drv, virtual add_if aif);
        this.gen2drv = gen2drv;
        this.aif = aif;
    endfunction

    task run();
        begin
            transaction trans;
            gen2drv.get(trans);
            aif.a <= trans.a;
            aif.b <= trans.b;
            aif.c <= trans.c;
            trans.display(" data from Driver");
        end
    endtask
endclass