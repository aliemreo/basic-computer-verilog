

module Register16bit(
    input Clock,
    input [15:0] I,
    input E,
    input [1:0] FunSel,
    output reg [15:0] Q // Declared as reg to save the previous state
    );
    
always @(posedge Clock) begin // begin1

    if(E) begin // begin2
        case(FunSel)
            2'b00: Q <= Q - 1; // Decrement if Funsel = 00
            2'b01: Q <= Q + 1; // Increment if Funsel = 01
            2'b10: Q <= I; // Load if Funsel = 10
            2'b11: Q <= 16'b0000_0000_0000_0000; // Clear if Funsel = 11
        endcase        
    end // endbegin2
    
    // else Q^+ <= Q; // Do not change the value of previous Q
    
end // endbegin1

endmodule
