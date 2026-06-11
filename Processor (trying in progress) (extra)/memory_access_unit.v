module memory_access_unit (
    input clk,
    input reset,
    input [31:0] alu_result,         // Address from ALU result
    input [31:0] write_data,         // Data to write to memory
    input mem_read,                  // Memory read enable
    input mem_write,                 // Memory write enable
    output reg [31:0] mem_data,      // Data read from memory
    output reg [31:0] write_back_data // Data to be passed for write-back stage
);

    // Memory array (256 words of 32 bits each)
    reg [31:0] memory [0:255];

    // Memory access logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset outputs on reset
            mem_data <= 32'b0;
            write_back_data <= 32'b0;
        end else begin
            // Handle memory read operation
            if (mem_read) begin
                mem_data <= memory[alu_result[7:0]]; // Read from memory
            end

            // Handle memory write operation
            if (mem_write) begin
                memory[alu_result[7:0]] <= write_data; // Write to memory
            end

            // Pass data to write-back stage
            write_back_data <= mem_data;
        end
    end

endmodule
