module sr(input pclk,preset_n,ss_i,send_data_i,lsbfe_i,cpha_i,cpol_i,miso_receive_sclk_i,miso_receive_sclk0_i,mosi_send_sclk_i,mosi_send_sclk0_i,miso_i,receive_data_i,
          input [7:0]data_mosi_i,
          output reg mosi_o,
          output [7:0]data_miso_o);

reg [7:0]temp;
reg [7:0]shift_register; 
reg [2:0]count,count1,count2,count3;

assign data_miso_o = receive_data_i ? temp : 8'h0;

// shift_Register block....
always @(posedge pclk or negedge preset_n) begin
    if(!preset_n)
        shift_register <= 8'b0;
     else 
        begin  
            if(send_data_i)
                shift_register <= data_mosi_i;
            else
                shift_register <= shift_register;
        end
end

//mosi_o block...
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        mosi_o <= 1'b0;
    else if(ss_i)
        mosi_o <= mosi_o;
    else
        begin
            if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
                begin
                    if(lsbfe_i)
                        begin
                            if(count <= 3'd7)
                                begin
                                    if(mosi_send_sclk_i)
                                        mosi_o <= shift_register[count];
                                    else
                                        mosi_o <= mosi_o;
                                end
                            else
                                mosi_o <= 3'd0;
                        end
                    else
                        begin
                            if(count1 >= 3'd0)
                                begin
                                    if(mosi_send_sclk_i)
                                        mosi_o <= shift_register[count1];
                                    else
                                        mosi_o <= mosi_o;
                                end
                            else
                                mosi_o <= 3'd7;
                        end
                end    
            else
                begin
                    if(lsbfe_i)
                        begin
                            if(count<=3'd7)
                                begin
                                    if(mosi_send_sclk0_i)
                                        mosi_o <= shift_register[count];
                                    else
                                        mosi_o <= mosi_o;
                                end
                            else
                                mosi_o <= 3'd0;
                        end
                    else
                        begin
                            if(count1 >= 3'd0)
                                begin
                                    if(mosi_send_sclk0_i)
                                        mosi_o <= shift_register[count1];
                                    else
                                        mosi_o <= mosi_o;
                                end
                            else
                                mosi_o <= 3'd7;
                        end
                end
        end
end


//count and count1 block...

always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        begin
            count  <= 3'b000;
            count1 <= 3'b111;
        end
    else if(ss_i)    
        begin
            count  <= count;
            count1 <= count1;
        end
    else 
        begin
            if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
                begin
                    if(lsbfe_i)
                        begin
                            if(count <= 3'd7)
                                begin
                                    if(mosi_send_sclk_i)
                                        count <= count + 1'b1;
                                    else
                                        count <= count;
                                end
                            else
                                count <= 3'd0;
                        end
                    else
                        begin
                            if(count1>=3'd0)
                                begin
                                    if(mosi_send_sclk_i)
                                        count1 <= count1 - 1'b1;
                                    else
                                        count1 <= count1;
                                end
                            else
                                count1  <= 3'd7;
                        end
                end         
            else  
                begin
                    if(lsbfe_i)
                        begin
                            if(count<=3'd7)
                                begin
                                    if(mosi_send_sclk0_i)
                                        count <= count + 1'b1;
                                    else
                                        count <= count;
                                end
                            else
                                count <= 3'd0;
                        end
                    else
                        begin
                            if(count1>=3'd0)
                                begin
                                    if(mosi_send_sclk0_i)
                                        count1 <= count1 - 1'b1;
                                    else
                                        count1 <= count1;
                                end
                            else
                                count1 <= 3'd7;
                        end
                end
        end            
end

// count2 and count3 block...
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        begin
            count2 <= 3'b000;
            count3 <= 3'b111;
        end
    else if(ss_i)
        begin
            count2 <= count2;
            count3 <= count3;
        end
    else
        begin
            if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
                begin
                    if(lsbfe_i)
                        begin
                            if(count2<=3'd7)
                                begin
                                    if(miso_receive_sclk0_i)
                                        count2 <= count2 + 1'b1;
                                    else
                                        count2 <= count2;           
                                end 
                            else
                                count2 <= 3'd0;
                        end
                    else
                        begin
                            if(count3>=3'd0)
                                begin
                                    if(miso_receive_sclk0_i)
                                        count3 <= count3 -1'b1;
                                    else
                                        count3 <= count3;
                                end
                            else
                                count3 <= 3'd7;
                        end                                               
                end  
            else 
            begin
                if(lsbfe_i)
                        begin
                            if(count2<=3'd7)
                                begin
                                    if(miso_receive_sclk_i)
                                        count2 <= count2 + 1'b1;
                                    else
                                        count2 <= count2;           
                                end 
                            else
                                count2 <= 3'd0;
                        end
                    else
                        begin
                            if(count3>=3'd0)
                                begin
                                    if(miso_receive_sclk_i)
                                        count3 <= count3 -1'b1;
                                    else
                                        count3 <= count3;
                                end
                            else
                                count3 <= 3'd7;
                        end 
            end

        end
end

// temp[count2] and temp[count3] block....
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        temp <= 8'b0;
    else if(ss_i)
        temp<=temp;
           // temp[count2] <= temp[count2];
          //  temp[count3] <= temp[count3];        
    else
        begin
            if((!cpha_i && cpol_i) || (!cpol_i && cpha_i))
                begin
                    if(lsbfe_i)
                        begin
                            if(count2<=3'd7)
                                begin
                                    if(miso_receive_sclk0_i)
                                        temp[count2] <= miso_i;
                                    else
                                        temp[count2] <= temp[count2];
                                end
                            else
                                temp[count2] <= 3'd0;
                        end  
                    else
                        begin
                            if(count3>=3'd0)
                                begin
                                    if(miso_receive_sclk0_i)
                                        temp[count3] <= miso_i;
                                    else
                                        temp[count3] <= temp[count3];
                                end
                            else
                                temp[count3] <= 3'd7;
                        end
                end
                    
            else
                begin
                    if(lsbfe_i)
                        begin
                            if(count2<=3'd7)
                                begin
                                    if(miso_receive_sclk_i)
                                        temp[count2] <= miso_i;
                                    else
                                        temp[count2] <= temp[count2];
                                end
                            else
                                temp[count2] <= 3'd0;
                        end
                    else
                        begin
                            if(count3>=3'd0)
                                begin
                                    if(miso_receive_sclk_i)
                                        temp[count3] <= miso_i;
                                    else
                                        temp[count3] <= temp[count3];
                                end
                            else
                                temp[count3] <= 3'd7;
                        end
                end
        end
end

endmodule