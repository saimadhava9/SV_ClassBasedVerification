class scoreboard;
    mailbox mon2sb;
    int passed = 0;
    int failed = 0;
    bit [8:0] ans;
    function new(mailbox mon2sb);
        this.mon2sb = mon2sb;
    endfunction

    task run();
         begin
            transaction trans;
            mon2sb.get(trans);
            trans.display("data from monitor");
           ans = trans.a + trans.b + trans.c;
           if ((trans.sum == (ans[7:0])) &&
               (trans.carry == (ans[8])))
                begin
                passed++;
                $display(" -- PASS --");
            	end 
            else 
            begin
                failed++;
                $display(" -- FAIL --");
            end
        $display(" -- --");
        end
        $display("RESULT: passed=%0d failed=%0d", passed, failed);
        if (failed != 0)
            $display("SystemVerilog adder test failed");
    endtask
endclass