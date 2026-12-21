module si_tb;
reg pclk,preset_n,pwrite_i,psel_i,penable_i,ss_i,receive_data_i,tip_i;
reg [31:0]paddr_i;
reg [7:0]pwdata_i,miso_data_i;
wire [7:0]pr_data_o,mosi_data_o;
wire mstr_o,cpha_o,cpol_o,lsbfe_o,spiswai_o,pready_o,pslverr_o,spi_interrupt_request_o,send_data_o;
wire [2:0]sppr_o,spr_o;
wire [1:0]spi_mode_o;


si dut(.pclk(pclk),.preset_n(preset_n),.paddr_i(paddr_i),.pwrite_i(pwrite_i),.psel_i(psel_i),.penable_i(penable_i),.ss_i(ss_i),.receive_data_i(receive_data_i),.tip_i(tip_i),.pwdata_i(pwdata_i),.miso_data_i(miso_data_i),.pr_data_o(pr_data_o),.mstr_o(mstr_o),.cpol_o(cpol_o),.cpha_o(cpha_o),.lsbfe_o(lsbfe_o),.spiswai_o(spiswai_o),.pready_o(pready_o),.pslverr_o(pslverr_o),.spi_interrupt_request_o(spi_interrupt_request_o),.send_data_o(send_data_o),.sppr_o(sppr_o),.spr_o(spr_o),.mosi_data_o(mosi_data_o),.spi_mode_o(spi_mode_o));

always #5 pclk = ~pclk;

task initialize;
begin
{pclk,preset_n,paddr_i,pwrite_i,psel_i,penable_i,receive_data_i,miso_data_i,pwdata_i} = 0;
{ss_i,tip_i} = 1'b1;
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

task inputs(input [31:0]addr);
begin
psel_i = 1'b1;
penable_i = 1'b0;
paddr_i = addr;
#10;
penable_i = 1'b1;
#20;
psel_i = 1'b0;
penable_i = 1'b0;
end
endtask

task wr_data(input [31:0]addr, input [7:0]data);
begin
pwrite_i = 1'b1;
pwdata_i = data;
inputs(addr);
end
endtask


task rd_data(input [31:0]addr);
begin
pwrite_i = 1'b0;
inputs(addr);
end
endtask

task r_data;
begin
receive_data_i = 1'b1;
#10;
receive_data_i = 1'b0;
end
endtask

initial begin
initialize;
reset;

//write operation...
wr_data(32'd0,8'b10101010);
#20;
wr_data(32'd1,8'b00010100);
#20;
wr_data(32'd2,8'b11111111);
#20;
wr_data(32'd5,8'b11111111);
#20;

ss_i = 1'b0;
tip_i = 1'b1;
miso_data_i = 8'b1;
r_data;
#10;

//read operation...
rd_data(32'd1);
#20;
rd_data(32'd2);
#20;
rd_data(32'd5);
#20;
rd_data(32'd0);
#20;
ss_i = 1'b1;
tip_i = 1'b0;

#50 $finish;
end
endmodule

