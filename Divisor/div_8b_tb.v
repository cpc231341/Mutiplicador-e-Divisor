`timescale 1ns / 1ps

module div_8b_tb;
    // Inputs
    reg clock;
    reg reset;
    reg inicio;
    reg [7:0] A;
    reg [7:0] B;
    
    // Outputs
    wire [7:0] quociente;
    wire ready;
    wire [15:0] resto_out;
    wire zero_div;
    
    // Instantiate the Unit Under Test (UUT)
    div_8b uut (
        .clock(clock),
        .reset(reset),
        .inicio(inicio),
        .A(A),
        .B(B),
        .quociente(quociente),
        .ready(ready),
        .resto_out(resto_out),
        .zero_div(zero_div)
    );
    
    // Clock generator (10ns period)
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end
    
    initial begin
        // Initialize Inputs
        reset = 1;
        inicio = 0;
        A = 0;
        B = 0;
        
        // Wait 20 ns for global reset to finish
        #20;
        
        reset = 0;
        
        // Test Case 1: Divisão normal (10/3)
        #10;
        A = 8'b00001010; // 10
        B = 8'b00000011; // 3
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        // Test Case 2: Divisão por zero
        A = 8'b00010100; // 20
        B = 8'b00000000; // 0
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        // Test Case 3: Dividendo zero (0/5)
        A = 8'b00000000; // 0
        B = 8'b00000101; // 5
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        // Test Case 4: Divisão com resto (15/4)
        A = 8'b00001111; // 15
        B = 8'b00000100; // 4
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        // Test Case 5: Máximo valor (255/1)
        A = 8'b11111111; // 255
        B = 8'b00000001; // 1
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        // Test Case 6: Divisão exata (200/50)
        A = 8'b11001000; // 200
        B = 8'b00110010; // 50
        inicio = 1;
        #10;
        inicio = 0;
        wait(ready);
        #10;
        
        $finish;
    end
    
    initial begin
        $monitor("Time = %t: A=%b (%d) / B=%b (%d) | Q=%b (%d) R=%b (%d) | Ready=%b ZeroDiv=%b",
                 $time, A, A, B, B, quociente, quociente, resto_out[15:8], resto_out[15:8], ready, zero_div);
    end
endmodule