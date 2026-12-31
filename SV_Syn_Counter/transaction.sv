class transaction;
    rand logic [3:0] data_in;
    rand logic load;
    rand logic up_down;
    rand logic reset_n;
    logic [3:0] data_out;

    constraint c_data_out { data_in inside {[2:14]}; }
  constraint c_load { load dist {0 := 120, 1 := 30}; }
  constraint c_reset_n { reset_n dist {0 := 15, 1 := 135}; }

    function void display(input string str);
        $display("-- --- --");
        $display("%s", str);
        $display("data_in: %b, load: %b, up_down: %b, reset_n: %b, data_out: %b", data_in, load, up_down, reset_n, data_out);
        $display("-- end --");
    endfunction

    function void post_randomize();
        display("post_randomize data");
    endfunction

endclass