class transaction;
    rand logic [3:0] data_in;
    rand logic load;
    rand logic up_down;
    logic reset_n;
    logic [3:0] data_out;

    constraint c_data_out { data_in inside {[2:14]}; }
  constraint c_load { load dist {0 := 120, 1 := 30}; }


    function void display(input string str);
        $display("-- --- --");
        $display("%s", str);
      $display("time =%0t, reset =%d, data_in:%d, load:%b, up_down:%b, data_out:%d",$time, reset_n, data_in, load, up_down, data_out);
        $display("-- end --");
    endfunction

    function void post_randomize();
        display("post_randomize data");
    endfunction

endclass