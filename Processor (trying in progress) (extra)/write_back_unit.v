module write_back_unit (
    input clk,
    input reset,
    input [31:0] write_back_data,  // Data to be written back to the register file
    input [4:0] write_reg,         // Destination register index
    output reg [31:0] registers [0:31] // Register file (32 registers, 32 bits each)
);

    // Write data to the register file on positive clock edge or reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset all registers to zero
            integer i;
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else begin
            // Write data to the specified register (if valid)
            if (write_reg != 0) begin // Prevent writing to $zero register
                registers[write_reg] <= write_back_data;
            end
        end
    end

endmodule
