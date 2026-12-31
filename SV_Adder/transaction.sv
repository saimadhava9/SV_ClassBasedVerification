class transaction;
  rand bit [7:0]a;
    rand bit [7:0]b;
    rand bit c;
    bit [7:0]sum;
    bit carry;

    function void post_randomize();
      $display("After randomizing: a=%0d, b=%0d, c_in=%0d", a, b, c);
    endfunction

    function void display(input string str);
        $display("%s: a=%0d b=%0d c=%0d sum=%0d carry=%0d",
                 str, a, b, c, sum, carry);
    endfunction
endclass
