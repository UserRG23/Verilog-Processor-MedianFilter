module processor( input         clk, reset,
                  output [31:0] PC,
                  input  [31:0] instruction,
                  output        WE,
                  output [31:0] address_to_mem,
                  output [31:0] data_to_mem,
                  input  [31:0] data_from_mem
                );
                
                wire branchBeq, branchJal, branchJalr, regWrite, memToReg, memWrite, aluSrc, auipcCon;
                wire branchJalx, branchOutcome;
                wire [2:0] immControl;
                wire [3:0] aluControl;

                wire [31:0] rd1, rd2, wd3, wd3ch;
                wire [31:0] srcB;
                wire [31:0] reg_alu;
                wire [31:0] imm_sum;
                wire [31:0] branchTarget;
                wire [31:0] imm_out;
                wire [31:0] alu_result;

                wire [31:0] pc_next, pc_plus;
                wire zeroN;

                regTr pcReg (clk, reset, pc_next, PC);

                pc_adder pcAdder (PC, pc_plus);

                controlUnit ctrlUnit(
                    instruction,
                    branchBeq,
                    branchJal,
                    branchJalr,
                    regWrite,
                    memToReg,
                    memWrite,
                    aluSrc,
                    auipcCon,
                    immControl,
                    aluControl);

                register my_reg (
                    clk,
                    instruction[19:15],
                    instruction[24:20],
                    instruction[11:7],
                    regWrite,
                    reset,
                    wd3ch,
                    rd1,
                    rd2
                );

                immediate_decoder immD (instruction, immControl, imm_out);

                adder imm_pc(imm_out, PC, imm_sum);

                mux alu_mux (aluSrc, rd2, imm_out, srcB);

                alu aluc (rd1, srcB, aluControl, zeroN, alu_result);

                mux alu_imm (branchJalr, imm_sum, alu_result, branchTarget);

                logicM branchL (zeroN, 
                    branchBeq, 
                    branchJal, 
                    branchJalr,
                    branchJalx,
                    branchOutcome
                );

                mux pc_mux (branchOutcome, pc_plus, branchTarget, pc_next);

                assign WE = memWrite;
                assign address_to_mem = alu_result;
                assign data_to_mem = rd2;

                mux regalu (branchJalx, alu_result, pc_plus, reg_alu);

                mux toregmux ( memToReg, reg_alu, data_from_mem, wd3);
                mux auipcmux ( auipcCon, wd3, imm_sum, wd3ch);

endmodule


module register (input clk,
                 input [4:0] a1, a2, a3,
                 input we3, reset,
                 input [31:0] wd3,
                 output [31:0] rd1, rd2);
    reg [31:0] registers [31:0];

    integer i;

    assign rd1 = registers[a1];
    assign rd2 = registers[a2];

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'b0;
            end
        end else if (we3) begin
            if (a3 == 5'b0) begin
                registers[a3] <= 32'b0;
            end
            else begin 
                registers[a3] <= wd3;
            end
        end
    end
endmodule


module floor_log (
    input [31:0] rs1,
    output  [31:0] rd
);
// 0000810B
    wire [31:0] a;
    assign a = {23'b0, rs1 [31:23]}; 

    assign rd = a - 32'd127;
endmodule


module alu (input[31:0] srcA, srcB,
            input[3:0] alu_control,
            output reg zeroN,
            output reg[31:0] result);

    wire [31:0] floor_result;
    floor_log flg (srcA, floor_result);

    always @(*) begin
        case (alu_control)
            4'b0000: result = srcA + srcB;
            4'b0001: result = srcA & srcB;
            4'b0010: result = srcA - srcB;
            4'b0011: result = srcA >> srcB;
            4'b0100: result = (srcA < srcB) ? 32'b0 : 32'b1;
            4'b0101: result = srcB; // LUI
            4'b0110: result = srcA << srcB;
            4'b0111: result = $signed(srcA) >>> srcB;
            4'b1000: result = floor_result;
            default: result = 0;
        endcase

        zeroN = (result == 0) ? 1'b1 : 1'b0;
    end
endmodule


module immediate_decoder (
    input wire [31:0] instruction,  
    input wire [2:0] immControl,   
    output reg [31:0] imm_out     
);

    always @* begin
        case (immControl)
            3'b000: begin // I-type
                imm_out = {{21{instruction[31]}}, instruction[30:20]};
            end
            3'b001: begin // S-type
                imm_out = {{21{instruction[31]}}, instruction[30:25], instruction[11:7]};
            end
            3'b010: begin // B-type
                imm_out = {{20{instruction[31]}}, instruction[7], instruction[30:25], instruction[11:8], 1'b0};
            end
            3'b011: begin // U-type
                imm_out = {instruction[31:12], 12'b0};
            end
            3'b100: begin // J-type
                imm_out = {{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
            end
            default: begin 
                imm_out = 32'b0;
            end
        endcase
    end

endmodule


module mux (input select,
            input [31:0] in0, in1,
            output reg [31:0] out);

    always @* begin
        if (select == 0)
            out = in0;
        else
            out = in1;
    end
endmodule



module logicM (input  zeroN, branchBeq, branchJal, branchJalr,
              output branchJalx, branchOutcome);
              assign branchJalx = branchJal | branchJalr;
              assign branchOutcome = (zeroN & branchBeq) | branchJalx;
endmodule


module adder(input [31:0] a, b,
             output [31:0] result);
                
             assign result = a + b;
endmodule


module pc_adder(input [31:0] a,
             output [31:0] result);

             assign result = (a == 32'hffffffff) ? 32'hffffffff : (a + 32'd4);
endmodule



module regTr (
    input clk,
    input reset,               
    input [31:0] in,
    output reg [31:0] out
);

    always @(posedge clk or posedge reset) begin
        if (reset)             
            out <= 32'b0;     
        else
            out <= in;
    end
endmodule


module controlUnit (
    input [31:0] instr,
    output reg branchBeq, branchJal, branchJalr, regWrite, memToReg, memWrite, aluSrc, auipcCon,
    output reg [2:0] immControl,
    output reg [3:0] aluControl
);

    always @(instr) begin 
        aluSrc = 0;
        aluControl = 4'b0000; 
        memWrite = 0;
        memToReg = 0;
        regWrite = 0;
        branchBeq = 0;
        branchJal = 0;
        branchJalr = 0;
        immControl = 0;
        auipcCon = 0;

        case (instr[6:0])
            7'b0110011: begin // add and srl sub sll
                aluSrc = 0;
                memWrite = 0;
                memToReg = 0;
                regWrite = 1;
                branchBeq = 0;
                branchJal = 0;
                branchJalr = 0;
                immControl = 3'bxxx;       
                case (instr[14:12])
                    3'b000: begin
                        if (instr[31:25] == 7'b0) begin 
                            aluControl = 4'b0000;  // ADD 
                        end
                        if (instr[31:25] == 7'b0100000) begin//sub 
                            aluControl = 4'b0010;
                        end
                    end

                    3'b001: begin // sll
                        aluControl = 4'b0110;
                    end

                    3'b111: begin // and
                        aluControl = 4'b0001;
                    end

                    3'b101: begin // srl sra
                        if (instr[31:25] == 7'b0) begin //srl
                            aluControl = 4'b0011;
                        end
                        if (instr[31:25] == 7'b0100000) begin//sra
                            aluControl = 4'b0111;
                        end
                    end
                endcase
            end

            7'b0010011: begin //addi
                aluSrc = 1;
                aluControl = 4'b0000;  // ADD 
                memWrite = 0;
                memToReg = 0;
                regWrite = 1;
                branchBeq = 0;
                branchJal = 0;
                branchJalr = 0;
                immControl = 3'b000;       
            end
            
            7'b1100011: begin  // beq, blt
                if (instr[14:12] == 3'b000) begin //beq
                    aluSrc = 0;
                    aluControl = 4'b0010;  // Sub 
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 0;
                    branchBeq = 1;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b010;       
                end
                if (instr[14:12] == 3'b100) begin //blt
                    aluSrc = 0;
                    aluControl = 4'b0100;  // slt but a and b is in different positions 
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 0;
                    branchBeq = 1;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b010;       
                end
            end

            7'b0000011: begin //lw 
                    aluSrc = 1;
                    aluControl = 4'b0000; //add 
                    memWrite = 0;
                    memToReg = 1;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b000;       
            end

            7'b0100011: begin //sw
                    aluSrc = 1;
                    aluControl = 4'b0000; //add 
                    memWrite = 1;
                    memToReg = 0;
                    regWrite = 0;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b001;       
            end

            7'b0110111: begin //lui
                    aluSrc = 1;
                    aluControl = 4'b0101; //lui 
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b011;       
            end

            7'b1101111: begin // jal
                    aluSrc = 1;
                    aluControl = 4'bxxxx; //undef 
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 1;
                    branchJalr = 0;
                    immControl = 3'b100;       
            end
            
            7'b1100111: begin // jalr
                    aluSrc = 1;
                    aluControl = 4'b0000; // add
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 1;
                    immControl = 3'b000;       
            end 

            7'b0010111: begin //auipc
                    aluSrc = 1;
                    aluControl = 4'b0000; // add
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'b011;       
                    auipcCon = 1;
            end

            7'b0001011: begin 
                    aluSrc = 0;
                    aluControl = 4'b1000; // floor_log
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 1;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 3'bxxx;       
            end

            default: begin
                    aluSrc = 0;
                    aluControl = 4'b0000;
                    memWrite = 0;
                    memToReg = 0;
                    regWrite = 0;
                    branchBeq = 0;
                    branchJal = 0;
                    branchJalr = 0;
                    immControl = 0;
                    auipcCon = 0;
            end
        endcase
    end
endmodule

