module sr_tb;
reg pclk,preset_n,ss_i,send_data_i,lsbfe_i,cpha_i,cpol_i,miso_receive_sclk_i,miso_receive_sclk0_i,mosi_send_sclk_i,mosi_send_sclk0_i,miso_i,receive_data_i;
reg [7:0]data_mosi_i;
wire mosi_o;
wire [7:0]data_miso_o;

reg spiswai_i;
reg [1:0]spi_mode_i;
reg [2:0]sppr_i,spr_i;
wire sclk_o,miso_receive_sclk0_o,miso_receive_sclk_o,mosi_send_sclk0_o,mosi_send_sclk_o;
wire [11:0]baud_rate_divisor_o;

//baud_rate_generator instantiation...
brg dut1(.pclk(pclk),.preset_n(preset_n),.spiswai_i(spiswai_i),.cpol_i(cpol_i),.cpha_i(cpha_i),.ss_i(ss_i),.spi_mode_i(spi_mode_i),.sppr_i(sppr_i),.spr_i(spr_i),.sclk_o(sclk_o),.miso_receive_sclk_o(miso_receive_sclk_o),.miso_receive_sclk0_o(miso_receive_sclk0_o),.mosi_send_sclk_o(mosi_send_sclk_o),.mosi_send_sclk0_o(mosi_send_sclk0_o),.baud_rate_divisor_o(baud_rate_divisor_o));

//shift_Register instantiation...
sr dut2(.pclk(pclk),.preset_n(preset_n),.ss_i(ss_i),.send_data_i(send_data_i),.lsbfe_i(lsbfe_i),.cpha_i(cpha_i),.cpol_i(cpol_i),.miso_receive_sclk_i(miso_receive_sclk_i),.miso_receive_sclk0_i(miso_receive_sclk0_i),.mosi_send_sclk_i(mosi_send_sclk_i),.mosi_send_sclk0_i(mosi_send_sclk0_i),.miso_i(miso_i),.receive_data_i(receive_data_i),.data_mosi_i(data_mosi_i),.mosi_o(mosi_o),.data_miso_o(data_miso_o));

always@(*) begin
    mosi_send_sclk_i     = mosi_send_sclk_o;
    mosi_send_sclk0_i    = mosi_send_sclk0_o;
    miso_receive_sclk_i  = miso_receive_sclk_o;
    miso_receive_sclk0_i = miso_receive_sclk0_o;
end

always #5 pclk = ~pclk;

task initialize;
begin
{pclk,cpha_i,cpol_i,lsbfe_i,ss_i,send_data_i} = 1'b0;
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

task br_inputs;
begin
ss_i = 1'b0;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
cpol_i = 1'b0;
cpha_i = 1'b0;
sppr_i = 3'b000;
spr_i = 3'b010;
#100;

/*
ss_i = 1'b0;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
cpol_i = 1'b0;
cpha_i = 1'b0;
sppr_i = 3'b000;
spr_i = 3'b010;
#100;

ss_i = 1'b0;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
cpol_i = 1'b1;
cpha_i = 1'b0;
sppr_i = 3'b000;
spr_i = 3'b010;
#100;

ss_i = 1'b0;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
cpol_i = 1'b0;
cpha_i = 1'b0;
sppr_i = 3'b000;
spr_i = 3'b010;
#100;
*/
end
endtask

task send_data;
begin
#20;
send_data_i = 1'b1;
#10;
send_data_i = 1'b0;
end
endtask

task receive_data;
begin
receive_data_i = 1'b1;
#10;
receive_data_i = 1'b0;
end
endtask

task data_mosi(input [7:0]mosi);
begin
data_mosi_i = mosi;
end
endtask

task data_miso(input miso);
begin
miso_i = miso;
end
endtask

initial 
begin
    initialize;
    reset;
    receive_data_i = 1'b0;
    lsbfe_i = 1'b1;
    data_miso(1'b1);
    data_mosi(8'b10101010);
    send_data;
     br_inputs;
    #700;
    receive_data;
    #200;
    $finish;
end

initial
$monitor("INPUTS pclk=%b preset_n=%b ss_i=%b send_data_i=%b lsbfe_i=%b cpha_i=%b cpol_i=%b miso_receive_sclk_i=%b miso_receive_sclk0_i=%b mosi_send_sclk_i=%b mosi_send_sclk0_i=%b data_mosi_i=%b miso_i=%b receive_data_i=%b spiswai_i=%b spi_mode_i=%b sppr_i=%b spr_i=%b OUTPUT sclk=%b miso_receive_sclk_o=%b miso_receive_sclk0_o=%b mosi_send_sclk_=%b mosi_send_sclk0_o=%b baud_rate_divisor_o=%b mosi_o=%b data_miso_o=%b",pclk,preset_n,ss_i,send_data_i,lsbfe_i,cpha_i,cpol_i,miso_receive_sclk_i,miso_receive_sclk0_i,mosi_send_sclk_i,mosi_send_sclk0_i,data_mosi_i,miso_i,receive_data_i,spiswai_i,spi_mode_i,sppr_i,spr_i,sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o,baud_rate_divisor_o,mosi_o,data_miso_o);
endmodule



