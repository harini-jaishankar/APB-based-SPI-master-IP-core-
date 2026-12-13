module ss_tb;
reg pclk,preset_n,mstr_i,spiswai_i,send_data_i;
reg [1:0]spi_mode_i;
reg [11:0]baud_rate_divisor_i;
wire receive_data_o,ss_o,tip_o;

// slave_select instantiation...
ss dut(.pclk(pclk),.preset_n(preset_n),.mstr_i(mstr_i),.spiswai_i(spiswai_i),.send_data_i(send_data_i),.spi_mode_i(spi_mode_i),.baud_rate_divisor_i(baud_rate_divisor_i),.receive_data_o(receive_data_o),.ss_o(ss_o),.tip_o(tip_o));

always #5 pclk = ~pclk;

task initialize;
begin
{pclk,preset_n,mstr_i,spiswai_i,send_data_i,baud_rate_divisor_i,spi_mode_i} = 0;
end
endtask

task reset;
begin
preset_n = 1'b0;
#10;
preset_n = 1'b1;
#10;
end
endtask 


initial begin
initialize;
reset;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
mstr_i = 1'b1;
baud_rate_divisor_i = 12'd16;
send_data_i = 1'b1;
#10;
send_data_i = 1'b0;
#1500 $finish;
end

initial
$monitor("Input pclk=%b preset_n=%b mstr_i=%b spiswai_i=%b send_data_i=%b spi_mode_i=%b baud_rate_divisor_i=%b receive_data_o=%b ss_o=%b tip_o=%b",pclk,preset_n,mstr_i,spiswai_i,send_data_i,spi_mode_i,baud_rate_divisor_i,receive_data_o,ss_o,tip_o);
endmodule

