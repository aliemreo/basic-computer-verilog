`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// 
// Create Date: 05/07/2025 10:23:27 PM
// Module Name: CPUSystem
// Project Name: Project-2
// 
// Revision 3.06 - Debbugging Ended
// Additional Comments: The primary module for the CPU system.
// 
//////////////////////////////////////////////////////////////////////////////////

module CPUSystem(
    input Clock,
    input Reset,
    output reg [11:0] T
);

    reg[2:0] RF_OutASel, RF_OutBSel, RF_FunSel;
    reg[3:0] RF_RegSel, RF_ScrSel;
    reg[4:0] ALU_FunSel;
    reg ALU_WF; 
    reg[1:0] ARF_OutCSel, ARF_OutDSel, ARF_FunSel;
    reg[2:0] ARF_RegSel;
    reg IR_LH, IR_Write, Mem_WR, Mem_CS;
    reg[1:0] MuxASel, MuxBSel, MuxCSel;
    reg MuxDSel;
    reg DR_E;
    reg[1:0] DR_FunSel;
    wire Z;
    wire C;
    wire N;
    wire O;
    reg T_Reset;

    wire [5:0] Opcode;
    wire [1:0] RegSel;    // Assuming this maps to a 2-bit field in IR
    wire [7:0] Address;   // Assuming this maps to an 8-bit field in IR
    wire [2:0] DestReg;   // Assuming this maps to a 3-bit field in IR
    wire [2:0] SrcReg1;   // Assuming this maps to a 3-bit field in IR
    wire [2:0] SrcReg2;   // Assuming this maps to a 3-bit field in IR

     


    assign Opcode = ALUSys.IROut[15:10];
    assign RegSel = ALUSys.IROut[9:8];   
    assign Address = ALUSys.IROut[7:0];   
    assign DestReg = ALUSys.IROut[9:7];   
    assign SrcReg1 = ALUSys.IROut[6:4];   
    assign SrcReg2 = ALUSys.IROut[3:1];   
                

    
    assign Z = ALUSys.ALU.FlagsOut[3]; // Z flag from bit 3 (as indicated by simulation)
    assign N = ALUSys.ALU.FlagsOut[2]; // N flag from bit 2
    assign C = ALUSys.ALU.FlagsOut[1]; // C flag from bit 1
    assign O = ALUSys.ALU.FlagsOut[0]; // O flag from bit 0



/*          Address
    LSB     0x001 
    MSB     0x002 
*/



    

    always @(*) begin
        

       if(!Reset) begin
           T_Reset <= 1'b0;
           RF_RegSel <= 4'b0000;
           RF_ScrSel <= 4'b0000;
           ALU_WF <= 1'b0; 
           ARF_RegSel <= 3'b000;
           IR_Write <= 1'b0;
           Mem_CS <= 1'b1;
           DR_E <= 1'b0;
           T <= 12'b000000000001;  //Reset T to T1

           RF_RegSel <= 4'b1111;   //Select all registers
           RF_FunSel <= 3'b011;    //Clear function
        
           ALUSys.ARF.PC.Q = 16'h0;
           ALUSys.ARF.AR.Q = 16'h0;
           ALUSys.ARF.SP.Q = 16'h00FF;
           ALUSys.IR.IROut = 16'h0;
           ALUSys.DR.DROut = 32'h0;
           ALUSys.ALU.FlagsOut = 4'b0000;
       end


       else begin
            RF_RegSel <= 4'b0000;
            RF_ScrSel <= 4'b0000;
            ALU_WF <= 1'b0; 
            ARF_RegSel <= 3'b000;
            IR_LH <= 1'b0;
            IR_Write <= 1'b0;

            Mem_CS <= 1'b1;
            DR_E <= 1'b0;

            

            
            
            case(T)
            12'b000000000001: begin
                IR_LH <= 1'b0;
                IR_Write <= 1'b1;
                ARF_OutDSel <= 2'b00;
                Mem_CS <= 1'b0;
                Mem_WR <= 1'b0;

                //PC Incrementation
                ARF_RegSel <= 3'b100;
                ARF_FunSel <= 2'b01;
                T_Reset <= 1'b0;

            end

            12'b000000000010: begin
                IR_LH <= 1'b1;
                IR_Write <= 1'b1;
                ARF_OutDSel <= 2'b00;
                Mem_CS <= 1'b0;
                Mem_WR <= 1'b0;


                //PC Incrementation
                ARF_RegSel <= 3'b100;
                ARF_FunSel <= 2'b01;
                T_Reset <= 1'b0;

            end

            default: begin
                T_Reset <= 1'b0;
                
                case(Opcode)
                    6'h00: begin
                        case(T)
                            12'b000000000100: begin
                            ARF_FunSel <= 2'b10;         
                            ARF_RegSel <= 3'b100;
                            MuxBSel <= 2'b11;

                            T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h01: begin  
                        if(Z == 1'b0) begin
                            case(T)
                                12'b000000000100: begin
                                    if(Z == 1'b0) begin
                                    ARF_FunSel <= 2'b10;
                                    ARF_RegSel <= 3'b100;
                                    MuxBSel <= 2'b11;
        
                                    end
                                    else T_Reset <= 1'b1;
                                end
                                default: T_Reset <= 1'b1;
                            endcase
                        end
                        else begin
                            case(T)
                                12'b000000000100: begin
                                    T_Reset <= 1'b1;
                                end
                                default: T_Reset <= 1'b1;
                            endcase
                        end
                    end
                    6'h02: begin
                        case(T)
                             12'b000000000100: begin
                                if(Z == 1'b1) begin
                                    ARF_FunSel <= 2'b10;
                                    ARF_RegSel <= 3'b100;
                                    MuxBSel <= 2'b11;
        
                                end
                                else T_Reset <= 1'b1;
                             end
                             12'b000000001000: begin
                                    T_Reset <= 1'b1;

                             end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h03: begin
                        case(T)
                            12'b000000000100: begin
                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b01;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                                end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b10;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                end
                            12'b000000100000: begin
                                MuxASel <= 2'b10;
                                case(ALUSys.IROut[9:8])
                                    2'b00: RF_RegSel <= 4'b1000;
                                    2'b01: RF_RegSel <= 4'b0100;
                                    2'b10: RF_RegSel <= 4'b0010;
                                    2'b11: RF_RegSel <= 4'b0001;
                                endcase
                                RF_FunSel <= 3'b010;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h04: begin
                        case(T)
                            12'b000000000100: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                
                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b00;
                                
                                Mem_WR <= 1'b1;                            
                                Mem_CS <= 1'b0;
                                
                                // SP decrementation to write MSB's at the next clock cycle
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                                
                                
                            end
                            12'b000000001000: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;

                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b01;
                                
                                Mem_WR <= 1'b1;
                                Mem_CS <= 1'b0;

                                //SP decrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;

                                
                               T_Reset <= 1'b1;
                            end
//                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h05: begin
                        case(T)
                            12'b000000000100: begin
                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                                end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b01;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                                end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b10;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                                end

                            12'b000000100000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b10;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                                end

                            12'b000001000000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b10;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                
                                end

                            12'b000010000000: begin
                                MuxASel <= 2'b10;
                                case(ALUSys.IROut[9:8])
                                    2'b00: RF_RegSel <= 4'b1000;
                                    2'b01: RF_RegSel <= 4'b0100;
                                    2'b10: RF_RegSel <= 4'b0010;
                                    2'b11: RF_RegSel <= 4'b0001;
                                endcase
                                RF_FunSel <= 3'b010;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end

                    6'h06: begin
                        case(T)
                            12'b000000000100: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b00;
                                
                                Mem_WR <= 1'b1;
                                Mem_CS <= 1'b0;
                                // SP decrementation to write MSB's at the next clock cycle
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                            end
                            12'b000000001000: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b01;
                                
                                Mem_WR <= 1'b1;
                                Mem_CS <= 1'b0;

                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                            end
                            12'b000000010000: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b10;
                                
                                Mem_WR <= 1'b1;
                                Mem_CS <= 1'b0;

                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                            end
                            12'b000000100000: begin 
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                ARF_OutDSel <= 2'b01;
                                MuxCSel <= 2'b11;
                                
                                Mem_WR <= 1'b1;
                                Mem_CS <= 1'b0;

                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                                
                                
                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end

                    6'h07: begin
                        case(T)
                            12'b000000000100: begin
                                ARF_OutCSel <= 2'b00;
                                MuxDSel <= 1'b1;
                                ALU_FunSel <= 5'b00000;
                                MuxCSel <= 2'b00;
                                ARF_OutDSel <= 2'b01;
                                Mem_WR <= 1'b1;             //CS ???
                                Mem_CS <= 1'b0;
                                // SP Decrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                            end
                            12'b000000001000: begin 
                                ARF_OutCSel <= 2'b00;
                                MuxDSel <= 1'b1;
                                ALU_FunSel <= 5'b00000;
                                MuxCSel <= 2'b01;
                                ARF_OutDSel <= 2'b01;
                                Mem_WR <= 1'b1;          
                                Mem_CS <= 1'b0;

                                //SP Decrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b00;
                            end
                            12'b000000010000: begin 
                                // VALUE -> PC
                                MuxBSel <= 2'b11;
                                ARF_RegSel <= 3'b100;
                                ARF_FunSel <= 2'b10;
                                
                                
                                T_Reset <= 1'b1;

                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h08: begin
                        case(T)
                            12'b000000000100: begin
                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b01;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                                // SP Incrementation
                                ARF_RegSel <= 3'b010;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b01;
                                DR_FunSel <= 2'b10;
                                DR_E <= 1'b1;
                                Mem_WR <= 1'b0;
                                Mem_CS <= 1'b0;

                            end
                            12'b000000100000: begin
                                MuxBSel <= 2'b10;
                                ARF_FunSel <= 2'b10;
                                ARF_RegSel <= 3'b100;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end



                    6'h19: begin
                        case(T)
                            12'b000000000100: begin
                                MuxASel <= 2'b11;
                                RF_FunSel <= 3'b100;
                                case(ALUSys.IROut[9:8])
                                    2'b00: RF_RegSel <= 4'b1000;
                                    2'b01: RF_RegSel <= 4'b0100;
                                    2'b10: RF_RegSel <= 4'b0010;
                                    2'b11: RF_RegSel <= 4'b0001;
                                endcase

                                // T_Reset <= 1'b1;                                         
                            end 
                            12'b000000001000: begin
                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    
                    6'h1A: begin
                        case(T)
                            12'b000000000100: begin
                                MuxASel <= 2'b11;
                                case(ALUSys.IROut[9:8])
                                    2'b00: RF_RegSel <= 4'b1000;
                                    2'b01: RF_RegSel <= 4'b0100;
                                    2'b10: RF_RegSel <= 4'b0010;
                                    2'b11: RF_RegSel <= 4'b0001;
                                endcase
                                RF_FunSel <= 3'b110;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end


                    6'h1E: begin
                        case(T)
                            12'b000000000100: begin
                                MuxBSel <= 2'b11;
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b10;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b01;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;
                            end
                            12'b000000100000: begin
                                MuxASel <= 2'b10;
                                RF_RegSel <= {1'b0, ALUSys.IROut[9:8]};
                                RF_FunSel <= 3'b010;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h1F: begin
                        case(T)
                            12'b000000000100: begin
                                MuxBSel <= 2'b11;
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b10;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b01;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000100000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000001000000: begin
                                ARF_OutDSel <= 2'b10; //or 2'b11
                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;
                            end

                            12'b000010000000: begin
                                MuxASel <= 2'b10;
                                RF_RegSel <= {1'b0, ALUSys.IROut[9:8]};
                                RF_FunSel <= 3'b010;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end

                    

                    6'h20: begin
                        case(T)
                            12'b000000000100: begin
                                MuxBSel <= 2'b11;
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b10;
                            end
                            12'b000000001000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b10001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b11;

                                ARF_OutDSel <= 2'b10; //or 2'b11
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000010000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b10001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b10;

                                ARF_OutDSel <= 2'b10; //or 2'b11
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000100000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b10001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b01;

                                ARF_OutDSel <= 2'b10; //or 2'b11
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;
                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000001000000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b10001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b00;

                                ARF_OutDSel <= 2'b10; //or 2'b11
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end
                    6'h24: begin
                        case(T)
                            12'b000000000100: begin
                                MuxASel <= 2'b11;
                                RF_ScrSel <= 4'b1000;
                                RF_FunSel <= 3'b100;
                            end
                            12'b000000001000: begin
                                RF_OutBSel <= 3'b100;
                                ARF_OutCSel <= 2'b10;
                                MuxDSel <= 1'b1;
                                ALU_FunSel <= 5'b00100;
                                ALU_WF <= 1'b1;

                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b10;
                            end
                            12'b000000010000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b00;

                                ARF_OutDSel <= 2'b10;  //2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;

                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b11;
                            end
                            12'b000000100000: begin
                                RF_OutBSel <= {1'b0, ALUSys.IROut[9:8]};
                                ALU_FunSel <= 5'b00001;
                                ALU_WF <= 1'b1;
                                MuxCSel <= 2'b01;

                                ARF_OutDSel <= 2'b10;  //2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b1;

                                T_Reset <= 1'b1;
                            end
                            default: T_Reset <= 1'b1;
                        endcase
                    end

        ////////////////////////////////////////////////////////////////////////////////////////////
                //     __6 bits____3 bits___3 bits__3 bits___
                //    |   OPCODE  | DSTREG | SREG1 | SREG2 |0|
                    
                    6'h09, 6'h0A, 6'h18: begin
                        if(ALUSys.IROut[9] == 0) begin     // Sending data to ARF
                            case(ALUSys.IROut[6])
                                    1'b0: begin             // Data comes from ARF
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxASel <= 2'b01;
                                                
                                                RF_ScrSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                if(ALUSys.IROut[15:10] != 6'h18) begin
                                                    RF_ScrSel <= 4'b1000;
                                                    if(ALUSys.IROut[15:10] == 6'h09) RF_FunSel <= 3'b001;
                                                    else RF_FunSel <= 3'b000;
                                                end
                                            end
                                            12'b000000010000: begin
                                                RF_OutBSel <= 3'b100;
                                                ALU_FunSel <= 5'b00001;//?????????????????????????????????
                                                if(ALUSys.IROut[15:10] == 6'h18) ALU_WF <= 1'b0;
                                                else ALU_WF <= 1'b1;
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010: ARF_RegSel <= 3'b001;
                                                    3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                RF_FunSel <= 3'b010;

                                                IR_Write <= 1'b0;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    1'b1: begin            // Data comes from RF
                                        case(T)
                                            12'b000000000100: begin 
                                                IR_Write <= 1'b0;
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                                ALU_FunSel <= 5'b10001;
                                                MuxASel <= 2'b00;
                                                
                                                RF_ScrSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                if(ALUSys.IROut[15:10] != 6'h18) begin
                                                    RF_ScrSel <= 4'b1000;
                                                    if(ALUSys.IROut[15:10] == 6'h09) RF_FunSel <= 3'b001;
                                                    else RF_FunSel <= 3'b000;
                                                end
                                            end
                                            12'b000000010000: begin
                                                RF_OutBSel <= 3'b100;
                                                ALU_FunSel <= 5'b10001;       //?????????????????????????????????
                                                if(ALUSys.IROut[15:10] == 6'h18) ALU_WF <= 1'b0;
                                                else ALU_WF <= 1'b1;
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010: ARF_RegSel <= 3'b001;
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                RF_ScrSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;

                                                IR_Write <= 1'b0;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end               
                            endcase
                        end
                        else begin                        // Sending data to RF
                            case(ALUSys.IROut[6])
                                    1'b0: begin          // Data comes from ARF
                                        case(T)
                                            12'b000000000100: begin
                                                
                                                IR_Write <= 1'b0;
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxASel <= 2'b01;
                                                
                                                RF_ScrSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                if(ALUSys.IROut[15:10] != 6'h18) begin
                                                    RF_ScrSel <= 4'b1000;
                                                    if(ALUSys.IROut[15:10] == 6'h09) RF_FunSel <= 3'b001;
                                                    else RF_FunSel <= 3'b000;
                                                end
                                            end
                                            12'b000000010000: begin
                                                if(Opcode != 6'h18) begin
                                                    RF_OutBSel <= 3'b100;
                                                    ALU_FunSel <= 5'b00001;
                                                    ALU_WF <= 1'b1;
                                                    MuxASel <= 2'b00;
                                                    case(ALUSys.IROut[9:7])
                                                        3'b100: RF_RegSel <= 4'b1000;
                                                        3'b101: RF_RegSel <= 4'b0100;
                                                        3'b110: RF_RegSel <= 4'b0010;
                                                        3'b111: RF_RegSel <= 4'b0001;
                                                    endcase
                                                    RF_FunSel <= 3'b010;
                                                    IR_Write <= 1'b0;
                                                end
        
                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    1'b1: begin         // Data comes from RF
                                        case(T)
                                            12'b000000000100: begin 
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                                ALU_FunSel <= 5'b10001;
                                                MuxASel <= 2'b00;
                                                
                                                RF_ScrSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                if(ALUSys.IROut[15:10] != 6'h18) begin
                                                    RF_ScrSel <= 4'b1000;
                                                    if(ALUSys.IROut[15:10] == 6'h09) RF_FunSel <= 3'b001;
                                                    else RF_FunSel <= 3'b000;
                                                end
                                            end
                                            12'b000000010000: begin
                                                RF_OutBSel <= 3'b100;
                                                ALU_FunSel <= 5'b10001;
                                                ALU_WF <= 1'b1;
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase
                                                RF_FunSel <= 3'b010;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                            endcase
                        end
                    end
                    6'h0B, 6'h0C, 6'h0D, 6'h0E, 6'h0F, 6'h10: begin
                        if(ALUSys.IROut[9] == 0) begin     // Sending data to ARF
                            case(ALUSys.IROut[6])
                                    1'b0: begin             // Data comes from ARF
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h0B)
                                                    ALU_FunSel <= 5'b01011;
                                                else if(ALUSys.IROut[15:10] == 6'h0C)
                                                    ALU_FunSel <= 5'b01100;
                                                else if(ALUSys.IROut[15:10] == 6'h0D)
                                                    ALU_FunSel <= 5'b01101;
                                                else if(ALUSys.IROut[15:10] == 6'h0E)
                                                    ALU_FunSel <= 5'b01110;
                                                else if(ALUSys.IROut[15:10] == 6'h0F)
                                                    ALU_FunSel <= 5'b01111;
                                                else 
                                                    ALU_FunSel <= 5'b00010;

                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                ARF_FunSel <= 2'b10;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    1'b1: begin            // Data comes from RF
                                        case(T)
                                            12'b000000000100: begin
                                                RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                MuxDSel <= 1'b0;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h0B)
                                                    ALU_FunSel <= 5'b11011;
                                                else if(ALUSys.IROut[15:10] == 6'h0C)
                                                    ALU_FunSel <= 5'b11100;
                                                else if(ALUSys.IROut[15:10] == 6'h0D)
                                                    ALU_FunSel <= 5'b11101;
                                                else if(ALUSys.IROut[15:10] == 6'h0E)
                                                    ALU_FunSel <= 5'b11110;
                                                else if(ALUSys.IROut[15:10] == 6'h0F)
                                                    ALU_FunSel <= 5'b11111;
                                                else 
                                                    ALU_FunSel <= 5'b10010;
                                                
                                                
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                ARF_FunSel <= 2'b10;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end               
                            endcase
                        end
                        else begin                        // Sending data to RF
                            case(ALUSys.IROut[6])
                                    1'b0: begin          // Data comes from ARF
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h0B)
                                                    ALU_FunSel <= 5'b01011;
                                                else if(ALUSys.IROut[15:10] == 6'h0C)
                                                    ALU_FunSel <= 5'b01100;
                                                else if(ALUSys.IROut[15:10] == 6'h0D)
                                                    ALU_FunSel <= 5'b01101;
                                                else if(ALUSys.IROut[15:10] == 6'h0E)
                                                    ALU_FunSel <= 5'b01110;
                                                else if(ALUSys.IROut[15:10] == 6'h0F)
                                                    ALU_FunSel <= 5'b01111;
                                                else 
                                                    ALU_FunSel <= 5'b00010;
                                                
                                                
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase 
                                                RF_FunSel <= 3'b010;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    1'b1: begin         // Data comes from RF
                                        case(T)
                                            12'b000000000100: begin
                                                RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                MuxDSel <= 1'b0;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h0B)
                                                    ALU_FunSel <= 5'b11011;
                                                else if(ALUSys.IROut[15:10] == 6'h0C)
                                                    ALU_FunSel <= 5'b11100;
                                                else if(ALUSys.IROut[15:10] == 6'h0D)
                                                    ALU_FunSel <= 5'b11101;
                                                else if(ALUSys.IROut[15:10] == 6'h0E)
                                                    ALU_FunSel <= 5'b11110;
                                                else if(ALUSys.IROut[15:10] == 6'h0F)
                                                    ALU_FunSel <= 5'b11111;
                                                else 
                                                    ALU_FunSel <= 5'b10010;
                                                
                                                
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase
                                                RF_FunSel <= 3'b010;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                            endcase
                        end
                    end
                    
                    6'h11, 6'h12, 6'h13, 6'h14, 6'h15, 6'h16, 6'h17: begin

                        if(ALUSys.IROut[9] == 0) begin     // Sending data to ARF
                            case({ALUSys.IROut[6], ALUSys.IROut[3]})
                                    2'b00: begin             // Data comes from ARF and ARF, so load SREG2 into S1 temporarily
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[2:1];
                                                MuxASel <= 2'b01;
                                                RF_RegSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                RF_OutBSel <= 3'b100;
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b00111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b01000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b01001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b01010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b00100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b00101;
                                                else 
                                                    ALU_FunSel <= 5'b00110;
                                                
                                                
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                ARF_FunSel <= 2'b10;

                                                T_Reset <= 1'b1;
                                            end
                                            default: T_Reset <= 1'b1;

                                        endcase
                                    end
                                    2'b01: begin            // Data comes from ARF and RF
                                        
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[2:1]};
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b10111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b11000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b11001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b11010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b10100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b10101;
                                                else 
                                                    ALU_FunSel <= 5'b10110;
                                                
                                                
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                ARF_FunSel <= 2'b10;

                                                T_Reset <= 1'b1;
                                            end
                                            default: T_Reset <= 1'b1;
                                        endcase
                                    end
                                    2'b10: begin            // Data comes from RF and ARF
                                        
                                        if(ALUSys.IROut[15:10] == 6'h17) begin
                                            case(T)
                                                12'b000000000100: begin
                                                    ARF_OutCSel <= ALUSys.IROut[2:1];
                                                    MuxASel <= 2'b01;
                                                    RF_RegSel <= 4'b1000;
                                                    RF_FunSel <= 3'b010;
                                                end
                                                12'b000000001000: begin
                                                    RF_OutBSel <= 3'b100;
                                                    RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                    MuxDSel <= 1'b1;
                                                    ALU_WF <= 1'b1;
                                                    ALU_FunSel <= 5'b00110;
                                                    
                    
                                                    MuxBSel <= 2'b00;
                                                    case(ALUSys.IROut[9:7])
                                                        3'b000: ARF_RegSel <= 3'b100;
                                                        3'b001: ARF_RegSel <= 3'b010;
                                                        3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                    endcase
                                                    ARF_FunSel <= 2'b10;

                                                    T_Reset <= 1'b1;
                                                end
                                                default: T_Reset <= 1'b1;
                                            endcase
                                        end

                                        else begin
                                            case(T)
                                                12'b000000000100: begin
                                                    ARF_OutCSel <= ALUSys.IROut[2:1];
                                                    MuxDSel <= 1'b1;
                                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                                    ALU_WF <= 1'b1;
                                                    if(ALUSys.IROut[15:10] == 6'h11)
                                                        ALU_FunSel <= 5'b10111;
                                                    else if(ALUSys.IROut[15:10] == 6'h12)
                                                        ALU_FunSel <= 5'b11000;
                                                    else if(ALUSys.IROut[15:10] == 6'h13)
                                                        ALU_FunSel <= 5'b11001;
                                                    else if(ALUSys.IROut[15:10] == 6'h14)
                                                        ALU_FunSel <= 5'b11010;
                                                    else if(ALUSys.IROut[15:10] == 6'h15)
                                                        ALU_FunSel <= 5'b10100;
                                                    else
                                                        ALU_FunSel <= 5'b10101;     
                                                    
                                                    
                                                    MuxBSel <= 2'b00;
                                                    case(ALUSys.IROut[9:7])
                                                        3'b000: ARF_RegSel <= 3'b100;
                                                        3'b001: ARF_RegSel <= 3'b010;
                                                        3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                    endcase
                                                    ARF_FunSel <= 2'b10;

                                                    T_Reset <= 1'b1;
                                                end
                                                default: T_Reset <= 1'b1;
                                            endcase
                                        end
                                    end
                                    2'b11: begin            // Data comes from RF and RF
                                        
                                        case(T)
                                            12'b000000000100: begin
                                                RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[2:1]};
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b10111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b11000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b11001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b11010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b10100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b10101;
                                                else 
                                                    ALU_FunSel <= 5'b10110;
                                                
                                                
                                                MuxBSel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b000: ARF_RegSel <= 3'b100;
                                                    3'b001: ARF_RegSel <= 3'b010;
                                                    3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                                endcase
                                                ARF_FunSel <= 2'b10;

                                                T_Reset <= 1'b1;
                                            end
                                            default: T_Reset <= 1'b1;
                                        endcase
                                    end               
                            endcase
                        end
                        else begin                        // Sending data to RF
                            case({ALUSys.IROut[6], ALUSys.IROut[3]})
                                    2'b00: begin             // Data comes from ARF and ARF, so load SREG2 into S1 temporarily
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[2:1];
                                                MuxASel <= 2'b01;
                                                RF_RegSel <= 4'b1000;
                                                RF_FunSel <= 3'b010;
                                            end
                                            12'b000000001000: begin
                                                RF_OutBSel <= 3'b100;
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b00111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b01000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b01001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b01010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b00100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b00101;
                                                else 
                                                    ALU_FunSel <= 5'b00110;
                                                
                                                
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase
                                                RF_FunSel <= 3'b010;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    2'b01: begin            // Data comes from ARF and RF
                                        case(T)
                                            12'b000000000100: begin
                                                ARF_OutCSel <= ALUSys.IROut[5:4];
                                                MuxDSel <= 1'b1;
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[2:1]};
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b10111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b11000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b11001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b11010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b10100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b10101;
                                                else 
                                                    ALU_FunSel <= 5'b10110;
                                                
                                                
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase
                                                RF_FunSel <= 3'b010;

                                                T_Reset <= 1'b1;
                                            end
                                        endcase
                                    end
                                    2'b10: begin            // Data comes from RF and ARF
                                        
                                        if(ALUSys.IROut[15:10] == 6'h17) begin
                                            case(T)
                                                12'b000000000100: begin
                                                    ARF_OutCSel <= ALUSys.IROut[2:1];
                                                    MuxASel <= 2'b01;
                                                    RF_RegSel <= 4'b1000;
                                                    RF_FunSel <= 3'b010;
                                                end
                                                12'b000000001000: begin
                                                    RF_OutBSel <= 3'b100;
                                                    RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                    MuxDSel <= 1'b1;
                                                    ALU_WF <= 1'b1;
                                                    ALU_FunSel <= 5'b00110;
                                                    
                    
                                                    MuxASel <= 2'b00;
                                                    case(ALUSys.IROut[9:7])
                                                        3'b100: RF_RegSel <= 4'b1000;
                                                        3'b101: RF_RegSel <= 4'b0100;
                                                        3'b110: RF_RegSel <= 4'b0010;
                                                        3'b111: RF_RegSel <= 4'b0001;
                                                    endcase
                                                    RF_FunSel <= 3'b010;


                                                    T_Reset <= 1'b1;
                                                end
                                            endcase
                                        end                        

                                        else begin
                                            case(T)
                                                12'b000000000100: begin
                                                    ARF_OutCSel <= ALUSys.IROut[2:1];
                                                    MuxDSel <= 1'b1;
                                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                                    ALU_FunSel <= 5'b00111;
                                                    ALU_WF <= 1'b1;
                                                    if(ALUSys.IROut[15:10] == 6'h11)
                                                        ALU_FunSel <= 5'b10111;
                                                    else if(ALUSys.IROut[15:10] == 6'h12)
                                                        ALU_FunSel <= 5'b11000;
                                                    else if(ALUSys.IROut[15:10] == 6'h13)
                                                        ALU_FunSel <= 5'b11001;
                                                    else if(ALUSys.IROut[15:10] == 6'h14)
                                                        ALU_FunSel <= 5'b11010;
                                                    else if(ALUSys.IROut[15:10] == 6'h15)
                                                        ALU_FunSel <= 5'b10100;
                                                    else
                                                        ALU_FunSel <= 5'b10101;
                                                    
                                                    
                                                    MuxASel <= 2'b00;
                                                    case(ALUSys.IROut[9:7])
                                                        3'b100: RF_RegSel <= 4'b1000;
                                                        3'b101: RF_RegSel <= 4'b0100;
                                                        3'b110: RF_RegSel <= 4'b0010;
                                                        3'b111: RF_RegSel <= 4'b0001;
                                                    endcase
                                                    RF_FunSel <= 3'b010;


                                                    T_Reset <= 1'b1;
                                                end
                                                default: T_Reset <= 1'b1;   
                                            endcase
                                        end
                                    end
                                    2'b11: begin            // Data comes from RF and RF
                                        
                                        case(T)
                                            12'b000000000100: begin
                                                T_Reset <= 1'b1;
                                                RF_OutASel <= {1'b0, ALUSys.IROut[5:4]};
                                                MuxDSel <= 1'b0;
                                                RF_OutBSel <= {1'b0, ALUSys.IROut[2:1]};
                                                ALU_FunSel <= 5'b00111;
                                                ALU_WF <= 1'b1;
                                                if(ALUSys.IROut[15:10] == 6'h11)
                                                    ALU_FunSel <= 5'b10111;
                                                else if(ALUSys.IROut[15:10] == 6'h12)
                                                    ALU_FunSel <= 5'b11000;
                                                else if(ALUSys.IROut[15:10] == 6'h13)
                                                    ALU_FunSel <= 5'b11001;
                                                else if(ALUSys.IROut[15:10] == 6'h14)
                                                    ALU_FunSel <= 5'b11010;
                                                else if(ALUSys.IROut[15:10] == 6'h15)
                                                    ALU_FunSel <= 5'b10100;
                                                else if(ALUSys.IROut[15:10] == 6'h16)
                                                    ALU_FunSel <= 5'b10101;
                                                else 
                                                    ALU_FunSel <= 5'b10110;
                                                
                                                
                                                MuxASel <= 2'b00;
                                                case(ALUSys.IROut[9:7])
                                                    3'b100: RF_RegSel <= 4'b1000;
                                                    3'b101: RF_RegSel <= 4'b0100;
                                                    3'b110: RF_RegSel <= 4'b0010;
                                                    3'b111: RF_RegSel <= 4'b0001;
                                                endcase
                                                RF_FunSel <= 3'b010;


                                                // T_Reset <= 1'b1;
                                            end
                                            default: T_Reset <= 1'b1;
                                        endcase
                                    end               
                            endcase
                        end
                    end

                
                    
                    6'h1B: begin
                        case(T)
                                // 12'b000000000100: begin
                                //     ARF_RegSel <= 3'b001;
                                //     MuxBSel <= 2'b11;
                                //     ARF_FunSel <= 2'b10;
                                // end
                                12'b000000000100: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b01;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000001000: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b10;
                                end
                                12'b000000010000: begin
                                    if(ALUSys.IROut[9] == 0) begin     // Sending data to ARF
                                        MuxBSel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b000: ARF_RegSel <= 3'b100;
                                            3'b001: ARF_RegSel <= 3'b010;
                                            3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                        endcase
                                        ARF_FunSel <= 2'b10;
                                    end

                                    else begin                               //Sending data to RF
                                        MuxASel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b100: RF_RegSel <= 4'b1000;
                                            3'b101: RF_RegSel <= 4'b0100;
                                            3'b110: RF_RegSel <= 4'b0010;
                                            3'b111: RF_RegSel <= 4'b0001;
                                        endcase
                                        RF_FunSel <= 3'b010;
                                    end

                                    T_Reset <= 1'b1;
                                end
                        endcase
                    end
                    6'h1C: begin       // ARF 16 bit oldugu icin opt. yapilabilir
                            case(T)
                                // 12'b000000000100: begin
                                //     ARF_RegSel <= 3'b001;
                                //     MuxBSel <= 2'b11;
                                //     ARF_FunSel <= 2'b10;
                                // end
                                12'b000000000100: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b01;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000001000: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b10;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000010000: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b10;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000100000: begin
                                    ARF_OutDSel <= 2'b10; // or 2'b11;
                                    Mem_WR <= 1'b0;
                                    Mem_CS <= 1'b0;
                                    DR_E <= 1'b1;
                                    DR_FunSel <= 2'b10;
                                end
                                12'b000001000000: begin
                                    if(ALUSys.IROut[9] == 0) begin     // Sending data to ARF
                                        MuxBSel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b000: ARF_RegSel <= 3'b100;
                                            3'b001: ARF_RegSel <= 3'b010;
                                            3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                        endcase
                                        ARF_FunSel <= 2'b10;
                                    end

                                    else    begin                            //Sending data to RF
                                        MuxASel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b100: RF_RegSel <= 4'b1000;
                                            3'b101: RF_RegSel <= 4'b0100;
                                            3'b110: RF_RegSel <= 4'b0010;
                                            3'b111: RF_RegSel <= 4'b0001;
                                        endcase
                                        RF_FunSel <= 3'b010;
                                    end

                                    T_Reset <= 1'b1;
                                end
                            endcase
                    end
                    6'h1D: begin   // Kac bit??
                        if(ALUSys.IROut[6] == 0) begin     // Sending data from ARF
                            case(T)
                                12'b000000000100: begin
                                    ARF_OutCSel <= ALUSys.IROut[5:4];
                                    MuxDSel <= 1'b1;
                                    ALU_FunSel <= 5'b00000;
                                    MuxCSel <= 2'b00;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b00;
                                end
                                12'b000000001000: begin
                                    ARF_OutCSel <= ALUSys.IROut[5:4];
                                    MuxDSel <= 1'b1;
                                    ALU_FunSel <= 5'b00000;
                                    MuxCSel <= 2'b01;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    T_Reset <= 1'b1;
                                end
                            endcase 
                        end
                        else begin     
                            case(T)
                                12'b000000000100: begin
                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                    ALU_FunSel <= 5'b10001;
                                    MuxCSel <= 2'b11;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000001000: begin
                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                    ALU_FunSel <= 5'b10001;
                                    MuxCSel <= 2'b10;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000010000: begin
                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                    ALU_FunSel <= 5'b10001;
                                    MuxCSel <= 2'b01;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    ARF_RegSel <= 3'b001;
                                    ARF_FunSel <= 2'b01;
                                end
                                12'b000000100000: begin
                                    RF_OutBSel <= {1'b0, ALUSys.IROut[5:4]};
                                    ALU_FunSel <= 5'b10001;
                                    MuxCSel <= 2'b00;

                                    ARF_OutDSel <= 2'b10;    // or 2'b11;
                                    Mem_CS <= 1'b0;
                                    Mem_WR <= 1'b1;

                                    T_Reset <= 1'b1;
                                end
                            endcase 
                        end
                    end
                    6'h23: begin
                        case(ALUSys.IROut[9])
                            1'd0: begin      // Data comes from ARF
                                case(T)
                                    12'b000000000100: begin
                                        MuxBSel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b000: ARF_RegSel <= 3'b100;
                                            3'b001: ARF_RegSel <= 3'b010;
                                            3'b010, 3'b011: ARF_RegSel <= 3'b001;
                                        endcase
                                        ARF_FunSel <= 2'b10;

                                        T_Reset <= 1'b1;
                                    end
                                endcase
                            end
                            1'd1: begin     // Data comes from RF
                                case(T)
                                    12'b000000000100: begin
                                        MuxASel <= 2'b10;
                                        case(ALUSys.IROut[9:7])
                                            3'b100: RF_RegSel <= 4'b1000;
                                            3'b101: RF_RegSel <= 4'b0100;
                                            3'b110: RF_RegSel <= 4'b0010;
                                            3'b111: RF_RegSel <= 4'b0001;
                                        endcase
                                        RF_FunSel <= 3'b010;

                                        T_Reset <= 1'b1;
                                    end
                                endcase
                            end
                        endcase
                    end
        //////////////////////////////////////////////////////////////
                    6'h21: begin
                        case(T)
                            12'b000000000100: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b01;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;

                                T_Reset <= 1'b1;
                            end
                        endcase
                    end
                    6'h22: begin
                        case(T)
                            12'b000000000100: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b01;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000001000: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000010000: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;

                                // AR Incrementation
                                ARF_RegSel <= 3'b001;
                                ARF_FunSel <= 2'b01;
                            end
                            12'b000000100000: begin
                                ARF_OutDSel <= 2'b10;    // or 2'b11;
                                Mem_CS <= 1'b0;
                                Mem_WR <= 1'b0;

                                DR_E <= 1'b1;
                                DR_FunSel <= 2'b10;

                                T_Reset <= 1'b1;
                            end
                        endcase

                    end
                    default: T_Reset <= 1'b1; 
                endcase
                end
            
        endcase
        // end
    end
end

always @(posedge Clock) begin
    if(T_Reset) begin
        T <= 12'b000000000001;

        T_Reset <= 1'b0;
    end
    else 
        T <= {T[10:0], T[11]};
end

ArithmeticLogicUnitSystem ALUSys(
        .RF_OutASel(RF_OutASel),   .RF_OutBSel(RF_OutBSel), 
        .RF_FunSel(RF_FunSel),     .RF_RegSel(RF_RegSel),
        .RF_ScrSel(RF_ScrSel),     .ALU_FunSel(ALU_FunSel),
        .ALU_WF(ALU_WF),           .ARF_OutCSel(ARF_OutCSel), 
        .ARF_OutDSel(ARF_OutDSel), .ARF_FunSel(ARF_FunSel),
        .ARF_RegSel(ARF_RegSel),   .IR_LH(IR_LH),
        .IR_Write(IR_Write),       .Mem_WR(Mem_WR),
        .Mem_CS(Mem_CS),           .MuxASel(MuxASel),
        .MuxBSel(MuxBSel),         .MuxCSel(MuxCSel),
        .Clock(Clock),             .DR_FunSel(DR_FunSel),
        .DR_E(DR_E),               .MuxDSel(MuxDSel) 
    ); 


endmodule