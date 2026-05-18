// clk is the reference clk given by the top module 
//wr_en is given by the testbench ----testbench is going to make sure that we are going to perform the write operation or the read operation 
//enb we going to get from the baud_rate_genrator --- when this enable signal is 1 then only the new bit (data) is sent by the SENDER
//data_in also we are going to get from the top module 
// tx is the serial data after getting the data from top module it is going to convert it to serial data so tx is the serial data 
// tx_busy will tell us if the sender is busy or free for communication 

module uart_sender(input clk,wr_en,enb,rst,input [7:0] data_in,output reg tx,output tx_busy);

always @(posedge clk)begin
        if(rst)  
            tx = 1'b1; // why it is 1 here why it is not 0 ?
end
    
parameter STATE_IDLE	= 2'b00;
parameter STATE_START	= 2'b01;
parameter STATE_DATA	= 2'b10;
parameter STATE_STOP	= 2'b11;

reg [7:0] data = 8'h00;
reg [2:0] bitpos = 3'h0; // it is bit position 
reg [1:0] state = STATE_IDLE;

always@(posedge clk)
    begin
        case (state)
	    STATE_IDLE: begin
		    if (wr_en) begin  // when the wr_en = 1 then we are going to start the FSM
			    state <= STATE_START; // from IDLE state it will go to start state 
			    data <= data_in; // the data that tb has given will be stored in the internal register (data)
			    bitpos <= 3'h0; // bit position will be initially 0 
		    end
	    end
	    STATE_START: begin
		    if (enb) begin // this enable is comming from BRG
			    tx <= 1'b0; 
			    state <= STATE_DATA; // this is the data state, it this is not happening we are going to stay in the same state 
		    end
	    end
	    STATE_DATA: begin
		    if (enb) begin // we will wait here for the enable
			    if (bitpos == 3'h7) // this bitpos is the counter I explained you yesterday
				    state <= STATE_STOP;
			    else
				    bitpos <= bitpos + 3'h1;
			    tx <= data[bitpos]; // here we are converting the parallel data into the serial data 
		    end
	    end
	    STATE_STOP: begin
		    if (enb) begin
			    tx <= 1'b1;
			    state <= STATE_IDLE;
		    end
	    end
	    default: begin
		    tx <= 1'b1;
		    state <= STATE_IDLE;
	    end
	    endcase
    end

    assign tx_busy = (state != STATE_IDLE); // if we are not in idle state the tx_busy = 1 or else it will be 0


endmodule