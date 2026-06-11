module decode_unit (
    input clk,
    input reset,
    input [31:0] instruction_in,  // Incoming instruction
    input [31:0] pc_in,           // Program counter value
    output reg [31:0] instruction_out, // Forwarded instruction
    output reg [4:0] rs,          // Source register 1 index
    output reg [4:0] rt,          // Source register 2 index
    output reg [4:0] rd,          // Destination register index
    output reg [5:0] opcode,      // Operation code
    output reg [5:0] funct,       // Function code for R-type instructions
    output reg [31:0] rs_data,    // Data from source register 1
    output reg [31:0] rt_data     // Data from source register 2
);

    // Register file (32 registers, 32 bits each)
    reg [31:0] registers [0:31];

    // Reset all outputs or perform decode operations
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Clear all outputs on reset
            instruction_out <= 32'b0;
            rs <= 5'b0;
            rt <= 5'b0;
            rd <= 5'b0;
            opcode <= 6'b0;
            funct <= 6'b0;
            rs_data <= 32'b0;
            rt_data <= 32'b0;
        end else begin
            // Pass instruction to output
            instruction_out <= instruction_in;
            
            // Decode fields from instruction
            opcode <= instruction_in[31:26]; // Opcode field
            rs <= instruction_in[25:21];    // Source register 1 index
            rt <= instruction_in[20:16];    // Source register 2 index
            rd <= instruction_in[15:11];    // Destination register index
            funct <= instruction_in[5:0];   // Function field
            
            // Fetch data from register file
            rs_data <= registers[rs];       // Data from rs
            rt_data <= registers[rt];       // Data from rt
        end
    end

endmodule
