`timescale 100ns / 1ps

module ALU_4bit(
    input  [3:0] a, b,
    input  [4:0] opcode,
    input        enable,
    output reg [3:0] result,
    output reg [3:0] ALU_hi,
    output reg       zero, negative, carry, overflow
);

    reg  [4:0] temp;
    wire [1:0] shamt = b[1:0];

    localparam  // Arithmetic operations
                ADD  = 5'b00000,
                SUB  = 5'b00001,
                INCA = 5'b00010,
                DECA = 5'b00011,
                MUL  = 5'b00100,
                DIV  = 5'b00101,
                // Logical operations
                AND  = 5'b00110,
                OR   = 5'b00111,
                XOR  = 5'b01000,
                NOT  = 5'b01001,
                NAND = 5'b01010,
                NOR  = 5'b01011,
                XNOR = 5'b01100,
                // Shifting & Rotating operations
                SLL  = 5'b01101,
                SRL  = 5'b01110,
                SRA  = 5'b01111,
                ROL  = 5'b10000,
                ROR  = 5'b10001,
                // Comparisons & Pass-through
                SLT  = 5'b10010,
                SLTU = 5'b10011,
                SGT  = 5'b10101,
                SGTU = 5'b10110;
                PASS = 5'b10100;

    always @(*) begin
        temp     = 5'b0;
        result   = 4'b0;
        ALU_hi   = 4'b0;
        carry    = 1'b0;
        overflow = 1'b0;
        zero     = 1'b0;
        negative = 1'b0;

        if (enable) begin
            case (opcode)
                ADD: begin
                    temp     = a + b;
                    result   = temp[3:0];
                    carry    = temp[4];
                    overflow = (a[3] == b[3]) && (result[3] != a[3]);
                end
                SUB: begin
                    temp     = a - b;
                    result   = temp[3:0];
                    carry    = (a >= b);
                    overflow = (a[3] != b[3]) && (result[3] != a[3]);
                end
                INCA: begin
                    temp     = a + 1;
                    result   = temp[3:0];
                    carry    = temp[4];
                    overflow = (a == 4'b0111);
                end
                DECA: begin
                    temp     = a - 1;
                    result   = temp[3:0];
                    carry    = (a >= 1);
                    overflow = (a == 4'b1000);
                end
                MUL: begin
                    {ALU_hi, result} = a * b;
                    carry    = |ALU_hi;
                    overflow = |ALU_hi;
                end
                DIV: begin
                    if (b == 4'b0000) begin
                        result   = 4'b0000;
                        ALU_hi   = 4'b0000;
                        overflow = 1'b1; // Divide-by-zero flag
                    end 
                  else begin
                        result   = a / b; // Quotient
                        ALU_hi   = a % b; // Remainder
                    end
                end

                AND:  result = a & b;
                OR:   result = a | b;
                XOR:  result = a ^ b;
                NOT:  result = ~a;
                NAND: result = ~(a & b);
                NOR:  result = ~(a | b);
                XNOR: result = ~(a ^ b);

                SLL:  result = a << shamt;
                SRL:  result = a >> shamt;
                SRA:  result = $signed(a) >>> shamt;
                ROL:  result = (shamt == 2'b00) ? a : ((a << shamt) | (a >> (4 - shamt)));
                ROR:  result = (shamt == 2'b00) ? a : ((a >> shamt) | (a << (4 - shamt)));

                SLT:  result = ($signed(a) < $signed(b)) ? 4'b0001 : 4'b0000;
                SLTU: result = (a < b)                   ? 4'b0001 : 4'b0000;
                SGT:  result = ($signed(a) > $signed(b)) ? 4'b0001 : 4'b0000;
                SGTU: result = (a > b)                   ? 4'b0001 : 4'b0000;
                PASS: result = b;

                default: result = 4'b0000;
            endcase

            zero     = (result == 4'b0000);
            negative = result[3];
        end
    end

endmodule
          
