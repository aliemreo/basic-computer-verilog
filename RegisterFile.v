`timescale 1ns / 1ps

module RegisterFile(
    input Clock,
    input [31:0] I,
    input [3:0] RegSel,
    input [3:0] ScrSel,
    input [2:0] FunSel,
    input [2:0] OutASel,
    input [2:0] OutBSel,
    output reg [31:0] OutA,
    output reg [31:0] OutB
);

// Declare output wires from each register
wire [31:0] R1_out, R2_out, R3_out, R4_out;
wire [31:0] S1_out, S2_out, S3_out, S4_out;

// Enable wires
wire en_R1, en_R2, en_R3, en_R4;
wire en_S1, en_S2, en_S3, en_S4;

// ---------- Register Enable Logic (based on RegSel table) ----------
assign en_R1 = RegSel[3];
assign en_R2 = RegSel[2];
assign en_R3 = RegSel[1];
assign en_R4 = RegSel[0];

assign en_S1 = ScrSel[3];
assign en_S2 = ScrSel[2];
assign en_S3 = ScrSel[1];
assign en_S4 = ScrSel[0];


// ---------- Instantiate all 8 Registers ----------
Register32bit R1 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_R1), .Q(R1_out));
Register32bit R2 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_R2), .Q(R2_out));
Register32bit R3 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_R3), .Q(R3_out));
Register32bit R4 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_R4), .Q(R4_out));

Register32bit S1 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_S1), .Q(S1_out));
Register32bit S2 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_S2), .Q(S2_out));
Register32bit S3 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_S3), .Q(S3_out));
Register32bit S4 (.Clock(Clock), .FunSel(FunSel), .I(I), .E(en_S4), .Q(S4_out));

// ---------- Output Routing ----------
always @(*) begin
    case (OutASel)
        3'b000: OutA = R1_out;
        3'b001: OutA = R2_out;
        3'b010: OutA = R3_out;
        3'b011: OutA = R4_out;
        3'b100: OutA = S1_out;
        3'b101: OutA = S2_out;
        3'b110: OutA = S3_out;
        3'b111: OutA = S4_out;
    endcase

    case (OutBSel)
        3'b000: OutB = R1_out;
        3'b001: OutB = R2_out;
        3'b010: OutB = R3_out;
        3'b011: OutB = R4_out;
        3'b100: OutB = S1_out;
        3'b101: OutB = S2_out;
        3'b110: OutB = S3_out;
        3'b111: OutB = S4_out;
    endcase
end

endmodule





module Register32bit(
    input Clock,
    input [2:0] FunSel,
    input [31:0] I,
    input E,
    output reg [31:0] Q
    );
    
    always @(posedge Clock) begin
    
        if(E) begin
            case(FunSel)
            
            3'b000 : Q <= Q - 1;
            3'b001 : Q <= Q + 1;
            3'b010 : Q <= I;
            3'b011 : Q <= 32'b0;
            3'b100 : begin
                         Q <= {24'b0, I[7:0]};
                     end
            3'b101 : begin
                        Q <= {16'b0, I[15:0]};         
                     end
            3'b110 : begin
                         Q <= {Q[23:0], I[7:0]};
                     end
            3'b111 : begin
                                
                             if(I[15]) Q <= {16'hFFFF, I[15:0]}; 
                             else Q <= {16'h0000, I[15:0]};          
                    
                     end
            
            endcase
        
        end
        // else Q^+ = Q // Do not change the previous value 
    end
    
endmodule

