`timescale 1ns / 1ps

module ArithmeticLogicUnit(
    input Clock,
    input [4:0] FunSel,
    input [31:0] A,
    input [31:0] B,
    input WF,
    output reg [3:0] FlagsOut,    // [Z, C, N, O] - Zero, Carry, Negative, Overflow
    output reg [31:0] ALUOut
);

    
    reg Z_new, C_new, N_new, O_new;
    reg Z_affected, C_affected, N_affected, O_affected;
    reg [32:0] temp; // 33-bit for carry detection
    
    
    always @(*) begin
        // Default assumption: no flags are affected
        Z_affected = 1'b0;
        C_affected = 1'b0;
        N_affected = 1'b0;
        O_affected = 1'b0;
        
        
        Z_new = 1'b0;
        C_new = 1'b0;
        N_new = 1'b0;
        O_new = 1'b0;
        
        case(FunSel)
            // A (16-bit or 32-bit)
            5'b00000: begin
                ALUOut = {{16{1'b0}}, A[15:0]};  // 16-bit A, zero-extended
                Z_new = (ALUOut == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b10000: begin
                ALUOut = A;                // 32-bit A
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // B (16-bit or 32-bit)
            5'b00001: begin
                ALUOut = {{16{1'b0}}, B[15:0]};  // 16-bit B, zero-extended
                Z_new = (ALUOut == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b10001: begin
                ALUOut = B;                // 32-bit B
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // NOT A (16-bit or 32-bit)
            5'b00010: begin
                ALUOut = {{16{1'b0}}, ~A[15:0]}; // 16-bit NOT A, zero-extended
                Z_new = (ALUOut == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b10010: begin
                ALUOut = ~A;               // 32-bit NOT A
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // NOT B (16-bit or 32-bit)
            5'b00011: begin
                ALUOut = {{16{1'b0}}, ~B[15:0]}; // 16-bit NOT B, zero-extended
                Z_new = (ALUOut == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b10011: begin
                ALUOut = ~B;               // 32-bit NOT B
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // A + B (16-bit or 32-bit)
            5'b00100: begin
                temp = {1'b0, A[15:0]} + {1'b0, B[15:0]};  // 16-bit addition with carry
                ALUOut = {{16{1'b0}}, temp[15:0]};  // 16-bit result, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = temp[16];
                N_new = ALUOut[15];
                O_new = (A[15] == B[15]) && (ALUOut[15] != A[15]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            5'b10100: begin
                temp = {1'b0, A} + {1'b0, B};  // 32-bit addition with carry
                ALUOut = temp[31:0];       // 32-bit result
                Z_new = (ALUOut == 0);
                C_new = temp[32];
                N_new = ALUOut[31];
                O_new = (A[31] == B[31]) && (ALUOut[31] != A[31]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            
            // A + B + Carry (16-bit or 32-bit)
            5'b00101: begin
                temp = {1'b0, A[15:0]} + {1'b0, B[15:0]} + {32'b0, FlagsOut[2]}; // 16-bit addition with previous carry
                ALUOut = {{16{1'b0}}, temp[15:0]};  // 16-bit result, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = temp[16];
                N_new = ALUOut[15];
                O_new = (A[15] == B[15]) && (ALUOut[15] != A[15]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            5'b10101: begin
                temp = {1'b0, A} + {1'b0, B} + {32'b0, FlagsOut[2]}; // 32-bit addition with previous carry
                ALUOut = temp[31:0];       // 32-bit result
                Z_new = (ALUOut == 0);
                C_new = temp[32];
                N_new = ALUOut[31];
                O_new = (A[31] == B[31]) && (ALUOut[31] != A[31]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            
            // A - B (16-bit or 32-bit)
            5'b00110: begin
                temp = {1'b0, A[15:0]} - {1'b0, B[15:0]}; // 16-bit subtraction with borrow
                ALUOut = {{16{1'b0}}, temp[15:0]};  // 16-bit result, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = ~temp[16];                       //CHANGED!!!
                N_new = ALUOut[15];
                O_new = (A[15] != B[15]) && (ALUOut[15] != A[15]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            5'b10110: begin
                temp = {1'b0, A} - {1'b0, B}; // 32-bit subtraction with borrow
                ALUOut = temp[31:0];       // 32-bit result
                Z_new = (ALUOut == 0);
                C_new = ~temp[32];                       //CHANGED!!!
                N_new = ALUOut[31];
                O_new = (A[31] != B[31]) && (ALUOut[31] != A[31]); 
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
                O_affected = 1'b1;
            end
            
            // A AND B (16-bit or 32-bit)
            5'b00111: begin
                ALUOut = {{16{1'b0}}, A[15:0] & B[15:0]}; // 16-bit AND, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b10111: begin
                ALUOut = A & B;            // 32-bit AND
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // A OR B (16-bit or 32-bit)
            5'b01000: begin
                ALUOut = {{16{1'b0}}, A[15:0] | B[15:0]}; // 16-bit OR, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11000: begin
                ALUOut = A | B;            // 32-bit OR
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // A XOR B (16-bit or 32-bit)
            5'b01001: begin
                ALUOut = {{16{1'b0}}, A[15:0] ^ B[15:0]}; // 16-bit XOR, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11001: begin
                ALUOut = A ^ B;            // 32-bit XOR
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // A NAND B (16-bit or 32-bit)
            5'b01010: begin
                ALUOut = {{16{1'b0}}, ~(A[15:0] & B[15:0])}; // 16-bit NAND, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11010: begin
                ALUOut = ~(A & B);         // 32-bit NAND
                Z_new = (ALUOut == 0);
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // LSL A (Logical Shift Left) (16-bit or 32-bit)
            5'b01011: begin
                temp[16:0] = {1'b0, A[15:0]} << 1; // 16-bit LSL
                ALUOut = {{16{1'b0}}, temp[15:0]};  // 16-bit result, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = A[15];             // Carry flag (bit shifted out)
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11011: begin
                temp = {1'b0, A} << 1;     // 32-bit LSL
                ALUOut = temp[31:0];       // 32-bit result
                Z_new = (ALUOut == 0);
                C_new = A[31];             // Carry flag (bit shifted out)
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // LSR A (Logical Shift Right) (16-bit or 32-bit)
            5'b01100: begin
                ALUOut = {{16{1'b0}}, A[15:0] >> 1}; // 16-bit LSR, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = A[0];              // Carry flag (bit shifted out)
                N_new = 1'b0;              // Negative flag (always 0 after LSR)
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11100: begin
                ALUOut = A >> 1;           // 32-bit LSR
                Z_new = (ALUOut == 0);
                C_new = A[0];              // Carry flag (bit shifted out)
                N_new = 1'b0;              // Negative flag (always 0 after LSR)
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            //BAK!!!

            // ASR A (Arithmetic Shift Right) (16-bit or 32-bit)
            5'b01101: begin
                ALUOut = {{16{1'b0}}, $signed(A[15:0]) >>> 1}; // 16-bit ASR, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = A[0];              // Carry flag (bit shifted out)
                N_new = A[15];             // Negative flag (preserved sign bit)
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11101: begin
                ALUOut = $signed(A) >>> 1; // 32-bit ASR
                Z_new = (ALUOut == 0);
                C_new = A[0];              // Carry flag (bit shifted out)
                N_new = A[31];             // Negative flag (preserved sign bit)
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // CSL A (Circular Shift Left) (16-bit or 32-bit)
            5'b01110: begin
                ALUOut = {{16{1'b0}}, {A[14:0], A[15]}}; // 16-bit CSL, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = A[15];             // Carry flag (bit rotated)
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11110: begin
                ALUOut = {A[30:0], A[31]}; // 32-bit CSL
                Z_new = (ALUOut == 0);
                C_new = A[31];             // Carry flag (bit rotated)
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            // CSR A (Circular Shift Right) (16-bit or 32-bit)
            5'b01111: begin
                ALUOut = {{16{1'b0}}, {A[0], A[15:1]}}; // 16-bit CSR, zero-extended
                Z_new = (ALUOut[15:0] == 0);
                C_new = A[0];              // Carry flag (bit rotated)
                N_new = ALUOut[15];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            5'b11111: begin
                ALUOut = {A[0], A[31:1]}; // 32-bit CSR
                Z_new = (ALUOut == 0);
                C_new = A[0];              // Carry flag (bit rotated)
                N_new = ALUOut[31];
                Z_affected = 1'b1;
                C_affected = 1'b1;
                N_affected = 1'b1;
            end
            
            default: begin
                ALUOut = 32'h0;
                // No flags affected by default
            end
        endcase
    end
    

    always @(posedge Clock) begin
        if (WF) begin

            FlagsOut[3] <= Z_affected ? Z_new : FlagsOut[3]; // Z flag (MSB)
            FlagsOut[2] <= C_affected ? C_new : FlagsOut[2]; // C flag
            FlagsOut[1] <= N_affected ? N_new : FlagsOut[1]; // N flag
            FlagsOut[0] <= O_affected ? O_new : FlagsOut[0]; // O flag (LSB)
        end
    end
endmodule