interface counter_if(input bit clk, 
                     input bit reset_n);
    logic [3:0] data_out;
    logic [3:0]data_in;
    bit load;
    bit up_down;

  clocking driver_d  @(posedge clk);
    default input #1;
        output data_in;
        output load;
        output up_down;
    endclocking

  modport drv (clocking driver_d);

endinterface: counter_if