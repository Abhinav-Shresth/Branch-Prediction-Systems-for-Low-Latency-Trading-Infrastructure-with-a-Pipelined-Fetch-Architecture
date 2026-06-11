module execute_unit (
    input clk,
    input reset,
    input [31:0] rs_data,        // Source register data 1
    input [31:0] rt_data,        // Source register data 2
    input [5:0] alu_function,    // ALU operation code (funct field)
    input [31:0] immediate,      // Immediate value
    input [4:0] destination_reg, // Destination register
    output reg [31:0] alu_result,// ALU result
    output reg [4:0] write_reg   // Register to write back to
);

    // Perform ALU operations on positive clock edge or reset
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            alu_result <= 32'b0;
            write_reg <= 5'b0;
        end else begin
            // Simplified ALU operation logic
            case (alu_function)
                6'b100000: alu_result <= rs_data + rt_data;  // ADD
                6'b100010: alu_result <= rs_data - rt_data;  // SUB
                6'b100100: alu_result <= rs_data & rt_data;  // AND
                6'b100101: alu_result <= rs_data | rt_data;  // OR
                default: alu_result <= 32'b0;                // Default to zero
            endcase

            // Assign destination register to write back
            write_reg <= destination_reg;
        end
    end

endmodule
