module gpio_ip (
    input clk,
    input rst,
    input write_en,
    input [1:0] addr_off,
    input [31:0] w_data,
    output reg [31:0] r_data,
    output [31:0] gpio_out
);

    reg [31:0] gpio_data;
    reg [31:0] gpio_dir;
    reg [31:0] gpio_read;

    always @(posedge clk) begin
        if(rst) begin
            gpio_data <= 32'd0;
            gpio_dir  <= 32'd0;
        end
        else if(write_en) begin
            case (addr_off)
                2'b00: gpio_data <= w_data;
                2'b01: gpio_dir  <= w_data;
            endcase
        end
    end

    assign gpio_out = gpio_data & gpio_dir;

    always @(*) begin
        gpio_read = gpio_out;
        case (addr_off)
            2'b00: r_data = gpio_data;
            2'b01: r_data = gpio_dir;
            2'b10: r_data = gpio_read;
            default: r_data = 32'd0;
        endcase
    end

endmodule