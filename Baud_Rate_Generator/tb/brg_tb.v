module brg_tb;
reg pclk,preset_n,spiswai_i,cpol_i,cpha_i,ss_i;
reg [1:0]spi_mode_i;
reg [2:0]sppr_i,spr_i;
wire sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o;
wire [11:0]baud_rate_divisor_o;

always #5 pclk = ~pclk;

brg dut(.pclk(pclk),
        .preset_n(preset_n),
        .spiswai_i(spiswai_i),
        .cpol_i(cpol_i),
        .cpha_i(cpha_i),
        .ss_i(ss_i),
        .spi_mode_i(spi_mode_i),
        .sppr_i(sppr_i),
        .spr_i(spr_i),
        .sclk_o(sclk_o),
        .miso_receive_sclk_o(miso_receive_sclk_o),
        .miso_receive_sclk0_o(miso_receive_sclk0_o),
        .mosi_send_sclk_o(mosi_send_sclk_o),
        .mosi_send_sclk0_o(mosi_send_sclk0_o),
        .baud_rate_divisor_o(baud_rate_divisor_o));

task initialize;
begin
{pclk,preset_n,spiswai_i,spi_mode_i,cpha_i,cpol_i,ss_i,sppr_i,spr_i} = 1'b0;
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

task inputs;
begin
ss_i = 1'b0;
spi_mode_i = 2'b00;
spiswai_i = 1'b0;
cpol_i = 1'b0;
cpha_i = 1'b1;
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

initial 
begin

initialize;
reset;
inputs;
#500 $finish;
end

initial
$monitor("Input pclk=%b,preset_n=%b,spiswai_i=%b,cpol_i=%b,cpha_i=%b,ss_i=%b,spi_mode_i=%b,sppr_i=%b,spr_i=%b, Output sclk_o=%b,miso_receive_sclk0_o=%b,miso_receive_sclk_o=%b,mosi_send_sclk0_o=%b,mosi_send_sclk_o=%b,baud_rate_divisor_o=%b",pclk,preset_n,spiswai_i,cpol_i,cpha_i,ss_i,spi_mode_i,sppr_i,spr_i,sclk_o,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk0_o,mosi_send_sclk_o,baud_rate_divisor_o);
endmodule
