module multi_16b (
    input clk,             // Clock principal do sistema
    input rst,             // Reset síncrono (reinicia tudo)
    input inicio,          // Sinal para iniciar a multiplicação
    input [7:0] A,         // Operando A (8 bits)
    input [7:0] B,         // Operando B (8 bits)
    output reg [15:0] Produto,   // Produto final (até 16 bits)
    output reg done,       // Flag indicando término da multiplicação
    output reg zero_flag,  // Flag indicando se o produto final é zero
    output reg overflow_flag // Flag indicando se houve overflow (produto maior que 8 bits)
);

    // Registradores internos para armazenar valores e estado
    reg [7:0] reg_A, reg_B;    // Cópias internas de A e B
    reg [15:0] acumulador;     // Acumulador do resultado parcial
    reg [3:0] count;           // Contador de ciclos (até 8 ciclos para 8 bits)
    reg busy;                  // Flag que sinaliza operação em andamento

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Em reset, zeramos todos os registradores e flags
            Produto <= 16'b0;
            reg_A <= 8'b0;
            reg_B <= 8'b0;
            acumulador <= 16'b0;
            count <= 4'b0;
            done <= 1'b0;
            busy <= 1'b0;
            zero_flag <= 1'b0;
            overflow_flag <= 1'b0;
        end 
        else if (inicio && !busy) begin
            // Início de uma nova multiplicação (somente se não estiver ocupada)
            reg_A <= A;
            reg_B <= B;
            acumulador <= 16'b0;
            count <= 4'b0;
            done <= 1'b0;
            busy <= 1'b1; // Ativa a multiplicação
        end 
        else if (busy) begin
            // Multiplicação em andamento
            if (count < 8) begin
                // Laço para cada bit de B (8 ciclos no total)
                if (reg_B[0]) begin
                    // Se o bit menos significativo de B for 1, soma A deslocado
                    acumulador <= acumulador + (reg_A << count);
                end
                // Desloca B para direita para avaliar o próximo bit
                reg_B <= reg_B >> 1;

                // Incrementa o contador de ciclos
                count <= count + 1;
            end 
            else begin
                // Após 8 ciclos, termina a multiplicação
                Produto <= acumulador;   // Resultado final
                done <= 1'b1;            // Sinaliza término

                // Verifica se o produto final é zero
                zero_flag <= (acumulador == 16'b0);

                // Verifica overflow (bits além dos 8 mais baixos)
                overflow_flag <= |acumulador[15:8];

                // Libera o estado de ocupado
                busy <= 1'b0;
            end
        end
    end

endmodule
