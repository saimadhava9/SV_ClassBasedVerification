class monitor;
    mailbox  mon2sb;
    virtual add_if aif;

    function new(mailbox mon2sb, virtual add_if aif);
        this.mon2sb = mon2sb;
        this.aif = aif;
    endfunction

    task run();
         begin
            transaction trans;
            trans = new();
            #1;
            trans.a = aif.a;
            trans.b = aif.b;
            trans.c = aif.c;
            trans.sum = aif.sum;
            trans.carry = aif.carry;
            mon2sb.put(trans);
        end
    endtask
endclass