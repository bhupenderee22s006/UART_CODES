module uart_top_tb;

reg clk,rst;
reg [7:0] data_in;
reg wr_en;

wire rdy;
reg rdy_clr;
wire [7:0] dout;

wire busy;

uart_top dut(rst,data_in,wr_en,clk,rdy_clr,rdy,busy,dout);

initial
begin
    {clk,rst,data_in,rdy_clr} = 0;
 end
 
 always #5 clk = ~clk;  // here we are generating the clock
 
 task send_byte(input [7:0] din);   // here the agenda is to send the parallel data
 
 begin
    @(negedge clk);
    data_in = din;
    wr_en = 1'b1;
    @(negedge clk) // then at the next negedge we will make the wr_en = 0
    wr_en = 0;
    
    end
    endtask
    
    
    task clear_ready; // we will create a task clear_ready 
    begin
    @(negedge clk)
        rdy_clr = 1'b1; // if this rdy_clr = 1, it will make the rdy = 1
        @(negedge clk)
            rdy_clr = 1'b0;
            
       end
       endtask
       
       
       initial
        begin
           @(negedge clk)
            rst = 1'b1;
            
            @(negedge clk)
            rst = 1'b0;
            
            send_byte(8'h41); // here I am passing some 8 bit of data 
            wait(!busy); // waiting for busy signal to become 0
            wait(rdy); //also will wait for rdy signal to be 1
            $display("recived data is %h",dout); // we will display the data here 
            clear_ready;
            
            
            send_byte(8'h55);
            wait(!busy);
            wait(rdy);
            $display("recived data is %h",dout);
            clear_ready;
            
            #400 $finish;
            
            end
endmodule
            
        