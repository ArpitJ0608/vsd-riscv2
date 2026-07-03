module spi_master (
    input clk,
    input rst,
    input write_en,
    input [1:0] addr_off,
    input [31:0] w_data,
    output reg [31:0] r_data,
    output sclk,
    output mosi,
    input miso,
    output reg cs_n
);

    reg [31:0] ctrl_reg;
    reg [31:0] status_reg;
    reg [7:0] tx_reg;
    reg [7:0] rx_reg;
    reg [2:0] bit_count;

    wire spi_clk;
    wire tick;
    reg [1:0] state;

    localparam IDLE     = 2'd0;
    localparam LOAD     = 2'd1;
    localparam TRANSFER = 2'd2;
    localparam DONE     = 2'd3;

    assign sclk = spi_clk;

    spi_clk_div clk_inst (
        .clk(clk),
        .rst(rst),
        .enable(ctrl_reg[0]),
        .clk_div(ctrl_reg[15:8]),
        .spi_clk(spi_clk),
        .tick(tick)
    );

    wire [7:0] rx_data;
    reg shift_en;
    reg load, busy;

    spi_shift shift_inst (
        .clk(clk),
        .rst(rst),
        .load(load),
        .shift_en(shift_en),
        .tx_data(tx_reg),
        .miso(miso),
        .mosi(mosi),
        .rx_data(rx_data)
    );

    always @(posedge clk) begin
        if (rst)
            bit_count <= 3'd0;
        else if (state == LOAD)
            bit_count <= 3'd0;
        else if (state == TRANSFER && tick)
            bit_count <= bit_count + 1'b1;
    end

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
        end else begin
            case (state)
                IDLE: 
                    if (ctrl_reg[0] && ctrl_reg[1])
                        state <= LOAD;

                LOAD: begin
                    state <= TRANSFER;
                    status_reg[0] <= 1'b1;
                    ctrl_reg[1]   <= 1'b0;
                end

                TRANSFER: 
                    if (bit_count == 3'd7 && tick)
                        state <= DONE;

                DONE: begin
                    state <= IDLE;
                    status_reg[0] <= 1'b0;
                    status_reg[1] <= 1'b1;
                    rx_reg <= rx_data;
                end

                default: state <= IDLE;
            endcase
        end
    end

    always @(*) begin
        load = 1'b0;
        shift_en = 1'b0;
        busy = 1'b0;
        cs_n = 1'b1;

        case (state)
            IDLE: begin
                busy = 1'b0;
                cs_n = 1'b1;
            end

            LOAD: begin
                load = 1'b1;
                busy = 1'b1;
                cs_n = 1'b0;
            end

            TRANSFER: begin
                busy = 1'b1;
                cs_n = 1'b0;
                if (tick)
                    shift_en = 1'b1;
            end

            DONE: begin
                busy = 1'b0;
                cs_n = 1'b1;
            end
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            ctrl_reg   <= 32'd0;
            status_reg <= 32'd0;
            tx_reg     <= 8'd0;
            rx_reg     <= 8'd0;
            bit_count  <= 3'd0;
        end
        else if (write_en) begin
            case (addr_off)
                2'b00: ctrl_reg <= w_data;
                2'b01: tx_reg   <= w_data[7:0];
                2'b11: if (w_data[1])
                    status_reg[1] <= 1'b0;
            endcase
        end
    end

    always @(*) begin
        case (addr_off)
            2'b00: r_data = ctrl_reg;
            2'b01: r_data = {24'd0, tx_reg};
            2'b10: r_data = {24'd0, rx_reg};
            2'b11: r_data = status_reg;
            default: r_data = 32'd0;
        endcase
    end

endmodule