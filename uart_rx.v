
//clken we are getting from the baud_rate_genrator
//rdy = 1 means the slave is ready to accept next frame 


module uart_reciever(input clk,rst,rx,rdy_clr,clken,output reg  rdy,output reg [7:0] data_out);

always@(posedge clk)
    if(rst) begin //if the rst is high then the ready = 0 and data_out will also be 0 
        rdy <= 0;
        data_out <= 0;
    end
        
        
parameter RX_STATE_START = 2'b00;
parameter RX_STATE_data_out = 2'b01;
parameter RX_STATE_STOP	 = 2'b10;

reg [1:0] state = RX_STATE_START;  // initially we have set this state to the start state 
reg [3:0] sample = 0; // we are going to take an internal variable sample 
reg [3:0] index = 0;
reg [7:0] temp = 8'b0;


always @(posedge clk) begin

	if (rdy_clr) // when rdy_clr  =1 the rdy = 0, rdy_clr we are getting from the testbench
		rdy <= 0;

	if (clken) begin
		case (state)
		RX_STATE_START: begin
			/*
			* Start counting from the first low sample, once we've
			* sampled a full bit, start collecting data_out bits.
			*/
			if (!rx && sample != 0) //to start the transaction rx = 1 so that is why checking for rx !=0
				sample <= sample + 4'b1;
				

			if (sample == 15) begin  // if sample reaches 15 that means our start bit has been sampled succesfully 
				state <= RX_STATE_data_out;
				index <= 0;
				sample <= 0;
				temp <= 0;
			end
		end
		RX_STATE_data_out: begin
			sample <= sample + 4'b1;
			if (sample == 4'h8) begin
				temp[index] <= rx;
				index <= index + 4'b1;
			end
			if (index == 8 && sample == 15)
				state <= RX_STATE_STOP;
		end
		RX_STATE_STOP: begin
			/*
			 * Our baud clock may not be running at exactly the
			 * same rate as the transmitter.  If we think that
			 * we're at least half way into the stop bit, allow
			 * transition into handling the next start bit.
			 */
			if (sample == 15 ) begin
				state <= RX_STATE_START;
				data_out <= temp;
				rdy <= 1'b1;
				sample <= 0;
			end else begin
				sample <= sample + 4'b1;
			end
		end
		default: begin
			state <= RX_STATE_START;
		end
		endcase
	end
end

endmodule
        