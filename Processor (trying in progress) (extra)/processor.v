module processor (
    input clk,
    input reset
);

    // Program Counter (PC)
    reg [31:0] pc;
    wire [31:0] next_pc;

    // Pipeline registers
    reg [31:0] if_id_instruction, if_id_pc;
    reg [31:0] id_ex_pc, id_ex_rs_data, id_ex_rt_data, id_ex_imm;
    reg [4:0] id_ex_rs, id_ex_rt, id_ex_rd;
    reg [5:0] id_ex_opcode, id_ex_funct;
    reg [31:0] ex_mem_alu_result, ex_mem_rt_data;
    reg [4:0] ex_mem_rd;
    reg ex_mem_mem_read, ex_mem_mem_write;
    reg [31:0] mem_wb_mem_data, mem_wb_alu_result;
    reg [4:0] mem_wb_rd;

    // Control Signals
    reg ex_mem_write_back_enable;
    reg mem_wb_write_back_enable;

    // Output connections from various pipeline stages
    wire [31:0] if_instruction_out;
    wire [31:0] id_rs_data, id_rt_data;
    wire [31:0] alu_result;
    wire [31:0] mem_data;
    wire [31:0] write_back_data;

    // Register File (shared across stages)
    wire [31:0] register_file[31:0];

    // Instantiate IF (Fetch) stage
    IF fetch_stage (
        .clk(clk),
        .reset(reset),
        .pc_in(pc),
        .next_pc(next_pc),
        .instruction_out(if_instruction_out)
    );

    // Instantiate ID (Decode) stage
    ID decode_stage (
        .clk(clk),
        .reset(reset),
        .instruction_in(if_id_instruction),
        .pc_in(if_id_pc),
        .instruction_out(),
        .rs(id_ex_rs),
        .rt(id_ex_rt),
        .rd(id_ex_rd),
        .opcode(id_ex_opcode),
        .funct(id_ex_funct),
        .rs_data(id_ex_rs_data),
        .rt_data(id_ex_rt_data)
    );

    // Instantiate EX (Execute) stage
    EX execute_stage (
        .clk(clk),
        .reset(reset),
        .rs_data(id_ex_rs_data),
        .rt_data(id_ex_rt_data),
        .funct(id_ex_funct),
        .imm(id_ex_imm),
        .rd(id_ex_rd),
        .alu_result(alu_result),
        .write_reg(ex_mem_rd)
    );

    // Instantiate MEM (Memory Access) stage
    MEM memory_stage (
        .clk(clk),
        .reset(reset),
        .alu_result(ex_mem_alu_result),
        .write_data(ex_mem_rt_data),
        .mem_read(ex_mem_mem_read),
        .mem_write(ex_mem_mem_write),
        .mem_data(mem_data),
        .write_back_data(mem_wb_mem_data)
    );

    // Instantiate WB (Write-back) stage
    WB write_back_stage (
        .clk(clk),
        .reset(reset),
        .write_back_data(write_back_data),
        .write_reg(mem_wb_rd),
        .register_file(register_file)
    );

    // Program Counter logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc <= 32'b0;
        end else begin
            pc <= next_pc;
        end
    end

    // Pipeline Registers Update
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset pipeline registers
            if_id_instruction <= 32'b0;
            if_id_pc <= 32'b0;

            id_ex_pc <= 32'b0;
            id_ex_rs_data <= 32'b0;
            id_ex_rt_data <= 32'b0;
            id_ex_imm <= 32'b0;
            id_ex_opcode <= 6'b0;
            id_ex_funct <= 6'b0;
            id_ex_rs <= 5'b0;
            id_ex_rt <= 5'b0;
            id_ex_rd <= 5'b0;

            ex_mem_alu_result <= 32'b0;
            ex_mem_rt_data <= 32'b0;
            ex_mem_rd <= 5'b0;
            ex_mem_mem_read <= 1'b0;
            ex_mem_mem_write <= 1'b0;
            ex_mem_write_back_enable <= 1'b0;

            mem_wb_mem_data <= 32'b0;
            mem_wb_alu_result <= 32'b0;
            mem_wb_rd <= 5'b0;
            mem_wb_write_back_enable <= 1'b0;
        end else begin
            // IF/ID pipeline registers
            if_id_instruction <= if_instruction_out;
            if_id_pc <= pc;

            // ID/EX pipeline registers
            id_ex_pc <= if_id_pc;
            id_ex_rs_data <= id_ex_rs_data;
            id_ex_rt_data <= id_ex_rt_data;
            id_ex_imm <= {{16{id_ex_rt_data[15]}}, id_ex_rt_data[15:0]}; // Sign-extend immediate
            id_ex_opcode <= id_ex_opcode;
            id_ex_funct <= id_ex_funct;
            id_ex_rs <= id_ex_rs;
            id_ex_rt <= id_ex_rt;
            id_ex_rd <= id_ex_rd;

            // EX/MEM pipeline registers
            ex_mem_alu_result <= alu_result;
            ex_mem_rt_data <= id_ex_rt_data;
            ex_mem_rd <= id_ex_rd;
            ex_mem_mem_read <= 1'b1; // Example: Set to 1 for testing
            ex_mem_mem_write <= 1'b0; // Example: Set to 0 for testing
            ex_mem_write_back_enable <= 1'b1; // Enable write-back

            // MEM/WB pipeline registers
            mem_wb_mem_data <= mem_data;
            mem_wb_alu_result <= ex_mem_alu_result;
            mem_wb_rd <= ex_mem_rd;
            mem_wb_write_back_enable <= ex_mem_write_back_enable;
        end
    end

    // Write-back data selection
    assign write_back_data = (mem_wb_write_back_enable) ? mem_wb_mem_data : mem_wb_alu_result;

endmodule
