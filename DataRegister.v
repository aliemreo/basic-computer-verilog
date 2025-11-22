`timescale 1ns / 1ps



module DataRegister(
    input Clock,
    input [7:0] I,
    input [1:0] FunSel,
    input E,
    output reg [31:0] DROut
    );
    
    always @(posedge Clock) begin
    
        if(E == 1'b1) begin
            case(FunSel) 
                2'b00: begin
                    if(I[7] == 1'b1) begin
                        DROut[31:8] <= 24'hFFF_FFF;
                    end
                    else DROut[31:8] <= 24'h000_000;
                    
                    DROut[7:0] <= I;
                end
                
                2'b01: begin
                        DROut[31:8] <= 24'h000_000;
                        DROut[7:0] <= I;                                            
                end
                
                2'b10: begin
                        DROut[31:8] <= DROut[23:0];                   
                        DROut[7:0] <= I;        
                end
                
                2'b11: begin
                        DROut[23:0] <= DROut[31:8];         
                        DROut[31:24] <= I;        
                end
                default: DROut <= DROut;

            endcase
        end

 
    end
    
endmodule
