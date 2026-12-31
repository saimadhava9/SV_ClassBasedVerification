interface counter_if(input logic clk);
    logic [3:0] data_out;
    logic [3:0]data_in;
    bit load;
    bit up_down;
    bit reset_n;

  clocking driver_d  @(posedge clk);
    default input #0 output #0;
        output data_in;
        output load;
        output up_down;
        output reset_n;
    endclocking

  modport drv (clocking driver_d);

endinterface: counter_if