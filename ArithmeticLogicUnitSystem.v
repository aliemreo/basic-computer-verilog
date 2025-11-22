`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/11/2025 10:23:27 PM
// Design Name: 
// Module Name: ArithmeticLogicUnitSystem
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module ArithmeticLogicUnitSystem(
    input[2:0] RF_OutASel, RF_OutBSel, RF_FunSel,
    input[3:0] RF_RegSel, RF_ScrSel,
    input[4:0] ALU_FunSel,
    input ALU_WF,
    input[1:0] ARF_OutCSel, ARF_OutDSel, ARF_FunSel,
    input[2:0] ARF_RegSel,
    input IR_LH, IR_Write, Mem_WR, Mem_CS,
    input[1:0] MuxASel, MuxBSel, MuxCSel,
    input MuxDSel,
    input DR_E,
    input[1:0] DR_FunSel,
    input Clock
    );
    
    // Declare internal wires
    wire[31:0] RF_OutA, RF_OutB;
    wire[31:0] MuxAOut, MuxBOut, MuxCOut, MuxDOut;
    wire[31:0] ALUOut;
    wire[3:0] FlagsOut;
    wire[15:0] OutC, OutD;
    wire[7:0] MemOut;
    wire[15:0] IROut;
    wire[31:0] DROut;
    
    // Declare outputs for simulation verification
    wire[31:0] OutA, OutB;
    wire[15:0] Address;
    
    // MUX A implementation
    reg[31:0] MuxA_Out;
    always @(*) begin
        case(MuxASel)
            2'b00: MuxA_Out = ALUOut;
            2'b01: MuxA_Out = {16'b0, OutC};
            2'b10: MuxA_Out = DROut; 
            2'b11: MuxA_Out = {24'b0, IROut[7:0]};
        endcase
    end
    assign MuxAOut = MuxA_Out;
    
    // MUX B implementation
    reg[31:0] MuxB_Out;
    always @(*) begin
        case(MuxBSel)
            2'b00: MuxB_Out = ALUOut;
            2'b01: MuxB_Out = {16'b0, OutC};
            2'b10: MuxB_Out = DROut;
            2'b11: MuxB_Out = {24'b0, IROut[7:0]};
        endcase
    end
    assign MuxBOut = MuxB_Out[15:0];
    
    // MUX C implementation
    reg[7:0] MuxC_Out;
    always @(*) begin
        case(MuxCSel)
            2'b00: MuxC_Out = ALUOut[7:0];
            2'b01: MuxC_Out = ALUOut[15:8];
            2'b10: MuxC_Out = ALUOut[23:16];
            2'b11: MuxC_Out = ALUOut[31:24];
        endcase
    end
    assign MuxCOut = MuxC_Out;
    
    // MUX D implementation
    reg[31:0] MuxD_Out;
    always @(*) begin
        case(MuxDSel)
            1'b0: MuxD_Out = RF_OutA;
            1'b1: MuxD_Out = {16'b0, OutC};
        endcase
    end
    assign MuxDOut = MuxD_Out;
    
    // Module instances
    RegisterFile RF(
        .I(MuxAOut),
        .OutASel(RF_OutASel),
        .OutBSel(RF_OutBSel),
        .FunSel(RF_FunSel),
        .RegSel(RF_RegSel),
        .ScrSel(RF_ScrSel),
        .Clock(Clock),
        .OutA(RF_OutA),
        .OutB(RF_OutB)
    );
    
    ArithmeticLogicUnit ALU(
        .A(MuxDOut),
        .B(RF_OutB),
        .FunSel(ALU_FunSel),
        .WF(ALU_WF),
        .Clock(Clock),
        .ALUOut(ALUOut),
        .FlagsOut(FlagsOut)
    );
    
    AddressRegisterFile ARF(
        .I(MuxBOut),
        .OutCSel(ARF_OutCSel),
        .OutDSel(ARF_OutDSel),
        .FunSel(ARF_FunSel),
        .RegSel(ARF_RegSel),
        .Clock(Clock),
        .OutC(OutC),
        .OutD(OutD)
    );
    
    Memory MEM(
        .Address(OutD),
        .Data(MuxC_Out),
        .WR(Mem_WR),
        .CS(Mem_CS),
        .Clock(Clock),
        .MemOut(MemOut)
    );
    
    DataRegister DR(
        .I(MemOut),
        .E(DR_E),
        .FunSel(DR_FunSel),
        .Clock(Clock),
        .DROut(DROut)
    );
    
    InstructionRegister IR(
        .I(MemOut),
        .Write(IR_Write),
        .LH(IR_LH),
        .Clock(Clock),
        .IROut(IROut)
    );
    
    // Expose signals needed for simulation checks
    // Critical fix: these need to connect directly to the internal values
    assign OutA = RF_OutA;  // Connect OutA to RF_OutA directly
    assign OutB = RF_OutB;  // Connect OutB to RF_OutB directly
    assign Address = OutD;  // Connect Address to OutD directly
    
endmodule