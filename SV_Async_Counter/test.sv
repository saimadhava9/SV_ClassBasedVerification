`include "environment.sv"

program test(counter_if vif);
    environment env;

    initial begin
        env = new(vif);
        env.run();
        $finish;
    end
endprogram