module si(input pclk,preset_n,pwrite_i,psel_i,penable_i,ss_i,receive_data,tip_i,
          input [31:0]paddr_i,
          input [7:0]pwdata_i,
          input [7:0]miso_data_i,
          output reg [7:0]pr_data_o,
          output mstr_o,cpol_o,cpha_o,lsbfe_o,spiswai_o,pready_o,pslverr_o,
          output reg spi_interrupt_request_o,send_data_o,
          output [2:0]sppr_o,spr_o,
          output reg [7:0]mosi_data_o,
          output reg [1:0]spi_mode_o);

localparam [1:0] idle   = 2'b00,
                 setup  = 2'b01,
                 enable = 2'b10;

localparam [1:0] spi_run  = 2'b00,
                 spi_wait = 2'b01,
                 spi_stop = 2'b10;

localparam [7:0] cr2_mask = 8'h1B,
                 br_mask  = 8'h77;

reg [1:0] state;
reg [7:0] spi_cr_1,spi_cr_2,spi_dr,spi_br;
reg [7:0]prmux;

wire [7:0] spi_sr;
wire wr_enb,rd_enb;
wire spif,sptef,modf,ssoe,sptie,spe,spie,modfen,spiswai_i,mstr;
wire [1:0] spi_mode_i = spi_mode_o;
wire sel_s,sel_p,sel_q,sel_r;

//pready_o
assign pready_o = (state == enable) ? 1'b1 : 1'b0;

//pslverr_o
assign pslverr_o = (state == enable) ? !tip_i : 1'b0;

//wr_enb
assign wr_enb = ((state == enable) && pwrite_i) ? 1'b1 : 1'b0;

//rd_enb
assign rd_enb = ((state == enable) && !pwrite_i) ? 1'b1 : 1'b0;

//spi_sr
assign spi_sr = preset_n ? {spif,1'b0,sptef,modf,4'b0} : 8'b00100000;

//spi_cr_1
always @(posedge pclk or negedge preset_n ) 
begin
    if(!preset_n)
        spi_cr_1 <= 8'h04;
    else if(!wr_enb)
         spi_cr_1 <= 8'h04;
    else
        begin
            if(paddr_i==3'b000)
               spi_cr_1 <= pwdata_i;
            else
                spi_cr_1 <= spi_cr_1;
        end
end


//spi_cr_2
always @(posedge pclk or negedge preset_n ) 
begin
    if(!preset_n)
        spi_cr_2 <= 8'h00;
    else if(!wr_enb)
        spi_cr_2 <= 8'h00;
    else    
        begin
            if(paddr_i==3'b001)
                spi_cr_2 <= (pwdata_i && cr2_mask);
            else
                spi_cr_2 <= spi_cr_2;
        end
end

//spi_br
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        spi_br <= 8'h00;
    else if(!wr_enb)
        spi_br <= 8'h00;
    else
        begin
            if(paddr_i==3'b010)
                spi_br <= pwdata_i && br_mask;
            else
                spi_br <= spi_br;
        end
end


//spi_dr
assign sel_s = ((!spiswai_i && spi_mode_i == 2'b01) || spi_mode_i == 2'b00);
assign sel_p = ((spi_dr == pwdata_i) && sel_s && (spi_dr != miso_data_i));
assign sel_q = sel_s && receive_data;

always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        spi_dr <= 8'b0;
    else if(!wr_enb)
        begin
            if(sel_p)
               spi_dr <= 8'b0;
            else
                spi_dr <= spi_dr;
        end
    else
        begin
            if(paddr_i==3'b101)
                spi_dr <= pwdata_i; 
            else
                begin
                    if(sel_q)
                        spi_dr <= miso_data_i;
                    else
                        spi_dr <= spi_dr;
                end
        end    
end


//send_data_o...
assign sel_r =  (((!spiswai_i && spi_mode_i==2'b01) || spi_mode_i==2'b00) && spi_dr==pwdata_i && spi_dr==miso_data_i);
always @(posedge pclk or negedge preset_n ) 
begin
    if(!preset_n)
        send_data_o <= 1'b0;
    else if(!wr_enb)
        send_data_o <= 1'b0;
    else
        begin
            if(sel_r)
                send_data_o <= 1'b1;
            else 
                send_data_o <= 1'b0;
        end
end

//mosi_data_o
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        mosi_data_o <= 8'b0;
    else if(sel_r)
        mosi_data_o <= spi_dr;
    else
        mosi_data_o <= mosi_data_o;
end

//spif
assign spif = spi_dr!=8'b00000000 ? 1'b1 : 1'b0;

// modf
assign modf = !ss_i & mstr & modfen & !ssoe;

//sptef
assign sptef = spi_dr==8'b00000000 ? 1'b1 : 1'b0;

//cr1,cr2,br--configuration
assign lsbfe_o = spi_cr_1[0];
assign ssoe = spi_cr_1[1];
assign cpha_o = spi_cr_1[2];
assign cpol_o = spi_cr_1[3];
assign mstr_o = spi_cr_1[4];
assign sptie = spi_cr_1[5];
assign spe = spi_cr_1[6];
assign spie = spi_cr_1[7];


assign spiswai_o = spi_cr_2[1];
assign modfen = spi_cr_2[4];

assign sppr_o = spi_br[6:4];
assign spr_o = spi_br[2:0];

//prdata_o..
always @(*) 
begin
    case(paddr_i)
        3'b000  : prmux = spi_cr_1;
        3'b001  : prmux = spi_cr_2;
        3'b010  : prmux = spi_br;
        3'b011  : prmux = spi_sr;
        3'b100  : prmux = 8'b0;
        3'b101  : prmux = spi_dr;
        default : prmux = 8'b0;
    endcase
    pr_data_o = rd_enb ? prmux : 8'b0;
end

//spi_interrupt_request
always @(*) 
begin
    if((!spie && !sptie))
        spi_interrupt_request_o <= 1'b0;
    else if(spie && !sptie)
        spi_interrupt_request_o <= spif  || modf;
    else if(!spie && sptie)
        spi_interrupt_request_o <= sptef;
    else
        spi_interrupt_request_o <= spif || modf || sptef;  
end

//APB SLAVE INTERFACE - FSM 
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        state <= idle;
    else   
        begin
            case(state)
                idle : if(psel_i && !penable_i)
                            state <= setup;
                setup : if(!psel_i)
                            state <= idle;
                        else if(psel_i && penable_i)
                            state <= enable;
                        else 
                            state <= setup;
                enable : if(!psel_i)
                            state <= idle;
                        else 
                            state <= setup;
                default : state <= idle;
            endcase    
        end
end


//SPI_MODE--FSM
always @(posedge pclk or negedge preset_n) 
begin
    if(!preset_n)
        spi_mode_o <= spi_run;
    else
        begin
            case(spi_mode_o)
                spi_run : if(!spe)
                                spi_mode_o <= spi_wait;
                          else
                                spi_mode_o <= spi_run;
                spi_wait : if(spe)
                                spi_mode_o <= spi_run;
                            else if(spiswai_i)
                                spi_mode_o <= spi_stop;
                spi_stop : if(!spiswai_i)
                                spi_mode_o <= spi_wait;
                            else if(spe)
                                spi_mode_o <= spi_run;   
                default :       spi_mode_o <= spi_run;
            endcase                         
        end
end

endmodule
