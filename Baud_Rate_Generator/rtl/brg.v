module brg(input pclk,preset_n,spiswai_i,cpol_i,cpha_i,ss_i,
                           input [1:0]spi_mode_i,
			               input [2:0]sppr_i,spr_i,
                           
						   output reg sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o,
						    output [11:0]baud_rate_divisor_o);
						   
reg [11:0]count;
wire pre_sclk;

assign baud_rate_divisor_o = (sppr_i + 1)*2**(spr_i + 1);
assign pre_sclk = cpol_i ? 1'b1 :1'b0;


// count architecture

always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
	  count <= 12'b0;
	else if(!ss_i && ((spi_mode_i == 2'b00) || ((spi_mode_i == 2'b01) && !spiswai_i)))
	  begin  
	    if(count == ((baud_rate_divisor_o/2)-1'b1))
		   count <= 12'b0;
		else 
            count <= count + 1'b1;

	  end
    else
      count <= 12'b0;
  end

  
// sclk architecture 

always@(posedge  pclk or negedge preset_n)
  begin 
    if(!preset_n)
	  sclk_o <= pre_sclk;
	  
	else if(!ss_i && ((spi_mode_i == 2'b00) || ((spi_mode_i == 2'b01) && !spiswai_i)))
	  begin
	    if(count == ((baud_rate_divisor_o/2)-1'b1))
		  sclk_o <= ~sclk_o;
		else   
           sclk_o <= sclk_o;	
		   
	  end
    else 
      sclk_o <= pre_sclk;
  end


//  send architecture

always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
	{mosi_send_sclk0_o,mosi_send_sclk_o} <= {1'b0,1'b0};
	else if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
	  begin 
	    if(sclk_o)
		  begin
		    if(count == ((baud_rate_divisor_o/2) - 2'b10))
			   mosi_send_sclk_o <= 1'b1;
			else
                mosi_send_sclk_o <= 1'b0;
			end
		
		else
			mosi_send_sclk_o <= 1'b0;
	  end
    else
      begin
		if(sclk_o)
          mosi_send_sclk0_o <= 1'b0;
		else
			begin
			  if(count == (baud_rate_divisor_o/2)-2'b10)
			    mosi_send_sclk0_o <= 1'b1;
			  else
				mosi_send_sclk0_o <= 1'b0;
			end
      end
  end

// receive architecture

always@(posedge pclk or negedge preset_n)
  begin
    if(!preset_n)
	{miso_receive_sclk_o,miso_receive_sclk0_o} <= {1'b0,1'b0};
	else if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
	  begin 
	    if(sclk_o)
		  begin
		    if(count == ((baud_rate_divisor_o/2) -1'b1))
			   miso_receive_sclk0_o <= 1'b1;
			else
                miso_receive_sclk0_o <= 1'b0;
			end
		
		else
			miso_receive_sclk0_o <= 1'b0;
	  end
    else
      begin
		if(sclk_o)
          miso_receive_sclk_o <= 1'b0;
		else
			begin
			  if(count == ((baud_rate_divisor_o/2)-1'b1))
			    miso_receive_sclk_o <= 1'b1;
			  else
				miso_receive_sclk_o <= 1'b0;
			end
      end
  end  
  
endmodule
  