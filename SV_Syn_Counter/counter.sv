`timescale 1ns/100ps
module counter (input bit clock, reset_n, up_down, load,
		input logic [3:0]data_in,
		output logic [3:0] data_out);

always @ (posedge clock)
	begin
		if(!reset_n)
			data_out <= 4'd1;
		else if(load)
			data_out <= data_in;
		else if(up_down)
			data_out <= (data_out == 4'd10) ? 4'd1 : data_out + 4'd1;
		else
			data_out <= (data_out == 4'd1) ? 4'd10 : data_out - 4'd1;
		
	end
endmodule : counter
