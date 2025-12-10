module div_8b (
    // Entradas do módulo
    input clock,        // Sinal de clock (originalmente 'clk')
    input reset,        // Sinal de reset assíncrono (ativo alto) (originalmente 'rst')
    input inicio,       // Sinal para iniciar a operação
    input [7:0] A,      // Dividendo (8 bits)
    input [7:0] B,      // Divisor (8 bits)
    
    // Saídas do módulo
    output reg [7:0] quociente,  // Resultado da divisão (8 bits)
    output reg ready,            // Sinal de operação concluída (originalmente 'fim')
    output reg [15:0] resto_out, // Resto da divisão (16 bits, sendo os 8 MSB significativos)
    output reg zero_div          // Flag de divisão por zero
);
    
    // Registradores internos
    reg [15:0] divisor_reg;  // Armazena o divisor deslocado (originalmente 'divisor')
    reg [15:0] resto;        // Registro de resto parcial (16 bits)
    reg [3:0] count;         // Contador de iterações (0 a 8)
    reg busy;                // Flag indicando operação em progresso

    // Lógica principal - executa na borda de subida do clock ou do reset
    always @(posedge clock or posedge reset) begin
        // Reset assíncrono - inicializa todos os registradores
        if (reset) begin
            resto <= 0;            // Zera o registro de resto
            divisor_reg <= 0;       // Zera o registro do divisor
            quociente <= 0;         // Zera o quociente
            resto_out <= 0;         // Zera a saída de resto
            count <= 0;             // Zera o contador
            ready <= 0;             // Desativa sinal de pronto
            busy <= 0;              // Desativa flag de operação em curso
            zero_div <= 0;          // Desativa flag de divisão por zero
            
        // Início da operação quando sinal 'inicio' ativo e não há operação em curso
        end else if (inicio && !busy) begin
            // Verificação de divisão por zero
            if (B == 8'd0) begin
                zero_div <= 1'b1;   // Ativa flag de erro
                ready <= 1'b1;      // Indica conclusão imediata (com erro)
                busy <= 1'b0;        // Mantém circuito livre para nova operação
                
            // Se divisor válido (não-zero), inicia cálculo
            end else begin
                zero_div <= 1'b0;                    // Garante flag de erro desativada
                resto <= {8'd0, A};                  // Carrega dividendo nos 8 LSBs, MSBs zerados
                divisor_reg <= {B, 8'd0};             // Carrega divisor nos 8 MSBs, LSBs zerados
                count <= 8;                          // Inicia contador (8 iterações para 8 bits)
                ready <= 0;                           // Desativa sinal de pronto
                busy <= 1;                            // Indica operação em curso
            end
            
        // Durante a operação de divisão (executa 8 vezes)
        end else if (busy && count > 0) begin
            // Passo 1: Desloca o resto parcial para a esquerda
            resto = resto << 1;

            // Passo 2: Compara parte alta do resto com divisor
            if (resto[15:8] >= (divisor_reg >> 8)) begin
                // Se resto >= divisor: subtrai e seta bit do quociente
                resto[15:8] = resto[15:8] - (divisor_reg >> 8);
                resto[0] = 1'b1;  // Bit menos significativo = 1 (parte do quociente)
            end else begin
                // Caso contrário: apenas seta bit 0
                resto[0] = 1'b0;  // Bit menos significativo = 0
            end

            // Atualiza contador
            count <= count - 1;

            // Última iteração: finaliza operação
            if (count == 1) begin
                quociente <= resto[7:0];   // Os 8 LSBs contêm o quociente
                resto_out <= resto[15:8];  // Os 8 MSBs contêm o resto final
                ready <= 1;                // Ativa sinal de pronto
                busy <= 0;                 // Libera circuito para nova operação
            end
        end
    end
endmodule