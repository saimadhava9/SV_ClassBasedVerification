`include "environment.sv"

program test(add_if aif);
    environment env;

    initial begin
        env = new(aif);
        env.run();
    end
endprogram