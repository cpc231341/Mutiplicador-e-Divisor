`timescale 1ns / 1ps

module tb_multi_16b();
    // Inputs
    reg clk;
    reg rst;
    reg inicio;
    reg [7:0] A;
    reg [7:0] B;
    
    // Outputs
    wire [15:0] Produto;
    wire done;
    wire zero_flag;
    wire overflow_flag;
    
    // Instantiate the Unit Under Test (UUT)
    multi_16b uut (
        .clk(clk),
        .rst(rst),
        .inicio(inicio),
        .A(A),
        .B(B),
        .Produto(Produto),
        .done(done),
        .zero_flag(zero_flag),
        .overflow_flag(overflow_flag)
    );
    
    // Clock generation
    always #5 clk = ~clk;
    
    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 1;
        inicio = 0;
        A = 0;
        B = 0;
        
        // Wait 20 ns for global reset to finish
        #20;
        rst = 0;
        
        // Test Case 1: Simple multiplication (no overflow)
        $display("Test Case 1: 5 * 3");
        A = 8'd5;
        B = 8'd3;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 15)", Produto);
        $display("Zero flag: %b (Expected: 0)", zero_flag);
        $display("Overflow flag: %b (Expected: 0)", overflow_flag);
        #20;
        
        // Test Case 2: Multiplication with zero
        $display("\nTest Case 2: 0 * 100");
        A = 8'd0;
        B = 8'd100;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 0)", Produto);
        $display("Zero flag: %b (Expected: 1)", zero_flag);
        $display("Overflow flag: %b (Expected: 0)", overflow_flag);
        #20;
        
        // Test Case 3: Multiplication with overflow
        $display("\nTest Case 3: 200 * 2");
        A = 8'd200;
        B = 8'd2;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 400)", Produto);
        $display("Zero flag: %b (Expected: 0)", zero_flag);
        $display("Overflow flag: %b (Expected: 1)", overflow_flag);
        #20;
        
        // Test Case 4: Maximum values
        $display("\nTest Case 4: 255 * 255");
        A = 8'd255;
        B = 8'd255;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 65025)", Produto);
        $display("Zero flag: %b (Expected: 0)", zero_flag);
        $display("Overflow flag: %b (Expected: 1)", overflow_flag);
        #20;
        
        // Test Case 5: Back-to-back operations
        $display("\nTest Case 5: Back-to-back operations");
        $display("First operation: 10 * 20");
        A = 8'd10;
        B = 8'd20;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 200)", Produto);
        
        // Start next operation immediately
        $display("Second operation: 7 * 8");
        A = 8'd7;
        B = 8'd8;
        inicio = 1;
        #10;
        inicio = 0;
        wait(done);
        #10;
        $display("Result: %d (Expected: 56)", Produto);
        #20;
        
        // Test Case 6: Reset during operation
        $display("\nTest Case 6: Reset during operation");
        A = 8'd50;
        B = 8'd4;
        inicio = 1;
        #10;
        inicio = 0;
        #15; // Wait for a few cycles but not until done
        rst = 1;
        #10;
        rst = 0;
        $display("After reset - Done flag: %b (Expected: 0)", done);
        #20;
        
        $display("\nAll tests completed");
        $finish;
    end
    
endmodule