  //CLOCK GENERATION LOGIC FOR ACHIEVING A BAUD RATE OF 9600 


    module baud_rate_genrator(input clock,reset,output reg enb_tx,enb_rx);

        //I am taking these things as parameter here so that you can change it in future as per the requirement
        parameter clk_freq = 100000000; // SYSTEM CLOCK FREQUENCY (100 MHz)
        parameter baud_rate = 9600; //REQUIRED BAUD RATE
        reg [15:0] counter_tx; //REGISTER FOR CREATING THE SENDER CLOCK
        reg [15:0] counter_rx; // REGISTER FOR CREATING THE RECIEVER CLOCK
    
       // Here we are calculating the no. of cycles 
        parameter divisor_tx = clk_freq/baud_rate; //PRESCALAR OF SENDER 
        parameter divisor_rx = clk_freq/(16 *baud_rate);    //PRESCALAR OF RECIEVER
       
        // what will be Greater the divisor_tx or  the divisor_rx ?
                
       // as the BR = 9600 and Fclk = 100 MHz so the # cycles = Fclk / BR = 10416 cycles 
        
        //THIS IS THE SENDER CLOCK GENERATION LOGIC
        always@(posedge clock)
            begin
            
                // we will see here that if the reset is applies then we will make all these 0
                if(reset)  
                    begin
                        counter_tx <= 0;
                        enb_tx <= 0;
                     end

                //FOR 10,416 CLOCK CYCLES OF SYSTEM CLOCK 1 CLOCK CYCLE IS GENERATED
                     
                else if(counter_tx == divisor_tx - 1)
                    begin
                        enb_tx = 1;  // here when the count values has reached the # cycles then the enable for tx will be high for 1 clk cycles
                        counter_tx = 0;
                        
                     end
                  else
                    begin
                       counter_tx <= counter_tx + 1'b1;
                       enb_tx = 0;
                        
                   end
         end
         
         
        //THIS IS THE LOGIC FOR RECIEVER CLOCK
          
            always@(posedge clock)
                begin
                
                    if(reset)
                        begin
                            counter_rx <= 0;
                            enb_rx <= 0;
                         end
       
       //FOR GENERATING SENDER CLOCK
                         
                    else if(counter_rx == divisor_rx - 1)
                        begin
                            counter_rx <= 0;
                            enb_rx <= 1;
                            
                         end
                      else
                        begin
                            counter_rx <= counter_rx + 1;
                            enb_rx <= 0;
                            
                       end
             end
         
                
        
        
        
        
    endmodule
