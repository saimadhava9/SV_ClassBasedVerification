module adder (
  input  logic [7:0] a,
    input  logic [7:0]b,
    input  logic c_in,
    output logic [7:0]sum,
    output logic carry);
   
  wire [7:0] w1, w2, w3;
  wire [8:0]result; 
  assign result[0] = c_in;
  genvar i;
  generate
    begin
    for ( i =0; i<8; i++)
      begin
      xor xor1  (sum[i], a[i], b[i], result[i]);
      and and1  (w1[i], a[i], b[i]);
      and and2  (w2[i], a[i], result[i]);
      and and3  (w3[i], b[i], result[i]);
      or or1  (result[i+1], w1[i], w2[i], w3[i]);
      end
    end
  endgenerate
  assign carry = result[8];
endmodule