`timescale 1ns / 1ps

module AddressRegisterFile(
    input Clock,
    input [31:0] I,
    input [2:0] RegSel,
    input [1:0] FunSel,
    input [1:0] OutCSel,
    input [1:0] OutDSel,
    output reg [15:0] OutC,
    output reg [15:0] OutD
);
    wire en_PC = RegSel[2];
    wire en_SP = RegSel[1];
    wire en_AR = RegSel[0];

    wire [15:0] Q_PC, Q_SP, Q_AR;

    hw2_D_helper PC (.Clock(Clock), .I(I), .E(en_PC), .Funsel(FunSel), .Q(Q_PC));
    hw2_D_helper SP (.Clock(Clock), .I(I), .E(en_SP), .Funsel(FunSel), .Q(Q_SP));
    hw2_D_helper AR (.Clock(Clock), .I(I), .E(en_AR), .Funsel(FunSel), .Q(Q_AR));

    always @(*) begin
        case (OutCSel)
            2'b00: OutC = Q_PC;
            2'b01: OutC = Q_SP;
            default: OutC = Q_AR;
        endcase

        case (OutDSel)
            2'b00: OutD = Q_PC;
            2'b01: OutD = Q_SP;
            default: OutD = Q_AR;
        endcase
    end
endmodule

module hw2_D_helper(
    input Clock,
    input [31:0] I,
    input E,
    input [1:0] Funsel,
    output reg [15:0] Q
);

    initial begin
        Q = 16'h0000;
    end

    always @(posedge Clock) begin
        if (E) begin
            case (Funsel)
                2'b00: Q <= Q - 1;
                2'b01: Q <= Q + 1;
                2'b10: Q <= I[15:0];
                2'b11: Q <= 16'h0000;
            endcase
        end
        else begin
            Q <= Q;
        end
    end
endmodule
