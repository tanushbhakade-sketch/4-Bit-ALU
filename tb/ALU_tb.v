`timescale 100ns / 1ps
`include "ALU_4bit.v"

module ALU_4bit_tb;

    reg  [3:0] a, b;
    reg  [4:0] opcode;
    reg        enable;

    wire [3:0] result;
    wire [3:0] ALU_hi;
    wire       zero, negative, carry, overflow;

    ALU_4bit DUT (
        .a(a),
        .b(b),
        .opcode(opcode),
        .enable(enable),
        .result(result),
        .ALU_hi(ALU_hi),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    initial 
      begin
        $dumpfile("ALU_4bit.vcd");
        $dumpvars(0, ALU_4bit_tb);

        enable = 0; a = 4'b0000; b = 4'b0000; opcode = 5'b00000;
        #10;

        enable = 1;

        // ---------------- Arithmetic ----------------
        // ADD
        a = 4'b0011; b = 4'b0100; opcode = 5'b00000; #10;
        $display("ADD  : %d + %d = %d | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        // SUB
        a = 4'b0101; b = 4'b0011; opcode = 5'b00001; #10;
        $display("SUB  : %d - %d = %d | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        // INCA
        a = 4'b0111; b = 4'b0000; opcode = 5'b00010; #10;
        $display("INCA : %d + 1 = %d | Z=%b N=%b C=%b V=%b", a, result, zero, negative, carry, overflow);

        // DECA
        a = 4'b1000; b = 4'b0000; opcode = 5'b00011; #10;
        $display("DECA : %d - 1 = %d | Z=%b N=%b C=%b V=%b", a, result, zero, negative, carry, overflow);

        // MUL
        a = 4'b0101; b = 4'b0110; opcode = 5'b00100; #10;
        $display("MUL  : %d * %d = hi:%d lo:%d | Z=%b N=%b C=%b V=%b", a, b, ALU_hi, result, zero, negative, carry, overflow);

        // DIV (normal)
        a = 4'b1101; b = 4'b0100; opcode = 5'b00101; #10;
        $display("DIV  : %d / %d = Q:%d R:%d | Z=%b N=%b C=%b V=%b", a, b, result, ALU_hi, zero, negative, carry, overflow);

        // DIV (by zero)
        a = 4'b1001; b = 4'b0000; opcode = 5'b00101; #10;
        $display("DIV0 : %d / %d = Q:%d R:%d | Z=%b N=%b C=%b V=%b", a, b, result, ALU_hi, zero, negative, carry, overflow);

        // ---------------- Logical ----------------
        a = 4'b1100; b = 4'b1010;

        opcode = 5'b00110; #10;
        $display("AND  : %b & %b = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b00111; #10;
        $display("OR   : %b | %b = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b01000; #10;
        $display("XOR  : %b ^ %b = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b01001; #10;
        $display("NOT  : ~%b = %b | Z=%b N=%b C=%b V=%b", a, result, zero, negative, carry, overflow);

        opcode = 5'b01010; #10;
        $display("NAND : ~(%b & %b) = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b01011; #10;
        $display("NOR  : ~(%b | %b) = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b01100; #10;
        $display("XNOR : ~(%b ^ %b) = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        // ---------------- Shift & Rotate (shamt = b[1:0]) ----------------
        a = 4'b1001; b = 4'b0001;

        opcode = 5'b01101; #10;
        $display("SLL  : %b << %d = %b | Z=%b N=%b C=%b V=%b", a, b[1:0], result, zero, negative, carry, overflow);

        opcode = 5'b01110; #10;
        $display("SRL  : %b >> %d = %b | Z=%b N=%b C=%b V=%b", a, b[1:0], result, zero, negative, carry, overflow);

        opcode = 5'b01111; #10;
        $display("SRA  : %b >>> %d = %b | Z=%b N=%b C=%b V=%b", a, b[1:0], result, zero, negative, carry, overflow);

        opcode = 5'b10000; #10;
        $display("ROL  : %b rotL %d = %b | Z=%b N=%b C=%b V=%b", a, b[1:0], result, zero, negative, carry, overflow);

        opcode = 5'b10001; #10;
        $display("ROR  : %b rotR %d = %b | Z=%b N=%b C=%b V=%b", a, b[1:0], result, zero, negative, carry, overflow);

        // ---------------- Comparisons & Pass-through ----------------
        a = 4'b1110; b = 4'b0010; 

        opcode = 5'b10010; #10;
        $display("SLT  : %b < %b (signed)   = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b10011; #10;
        $display("SLTU : %b < %b (unsigned) = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b10101; #10;
        $display("SGT  : %b > %b (signed)   = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b10110; #10;
        $display("SGTU : %b > %b (unsigned) = %b | Z=%b N=%b C=%b V=%b", a, b, result, zero, negative, carry, overflow);

        opcode = 5'b10100; #10;
        $display("PASS : pass b (%b) = %b | Z=%b N=%b C=%b V=%b", b, result, zero, negative, carry, overflow);

        $finish;
    end

endmodule
