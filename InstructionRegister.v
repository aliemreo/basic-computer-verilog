`timescale 1ns / 1ps


module InstructionRegister(
    input Clock,
    input [7:0] I,
    input LH,
    input Write,
    output reg [15:0] IROut
    );
    
    always @(posedge Clock) begin
        
        if(Write) begin
        
            if(LH) begin
                IROut[15:8] <= I;
            end
            
            else IROut[7:0] <= I;
        
        end
        
        // else Q^+ = Q // save the previous value of Q 
    
    end
    
endmodule
