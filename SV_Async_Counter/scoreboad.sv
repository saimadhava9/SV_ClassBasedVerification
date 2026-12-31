class scoreboard;
    mailbox #(transaction) mon2sb;
    int test_pass, test_fail;
  logic [3:0] data = 4'd2;

    function new(mailbox #(transaction) mon2sb);
        this.mon2sb = mon2sb;
    endfunction

    task finish();
      $display("Test summary: Total test PASS =%0d, Total test FAIL =%0d\n", test_pass, test_fail);
    endtask

    task run();
        transaction trans;
       begin
          
            mon2sb.get(trans);
            trans.display("scoreboard data");
            if (!trans.reset_n)
             begin
                data = 4'd2;
             end

            else if( trans.load )
             begin
                data = trans.data_in;
             end
            else
             begin
                if(trans.up_down)
                begin
                    data = data + 4'd1 ;
                    if (data == 4'd15)
                        data = 4'd2;
                end
                else
                begin
                    data = data - 4'd1 ;
                    if (data == 4'd1)
                        data = 4'd14;
                end
             end
        end
      	
      $display(" \n data = %d \n",data);
        if (data == trans.data_out)
        begin
            $display("pass: data_out is %d", trans.data_out  );
            $display(" -- -- test PASS -- -- ");
            test_pass++;
            $display("Test summary: PASS =%d, FAIL =%d\n", test_pass, test_fail);
        end
        else
        begin
            $display("fail: unexpected condition");
            $display(" -- -- test FAIL -- -- ");
            test_fail++;
            $display("Test summary: PASS = %d, FAIL = %d\n", test_pass, test_fail);
        end
    endtask
endclass
