module gerenciador_de_interrupcao(
    input [31:0] Valor,
    input [31:0] EnderecoSO,
    input [31:0] ProximoPC,
    input HLT,                    // Sinal de fim de programa
    input TravaPC,                // Nao conta o quantum enquanto esperar por input ou output
    input [1:0] SinalMI,
    input clock,
    input ResetSignal,
    input [31:0] inReg10,
    output reg atualizarR10,      // 1 quando precisa alterar R10 (momento de acesso a memoria/SO), 0 caso contrario
    output reg atualizarR11,      // 1 quando precisa alterar R11 (numero do programa em execucao), 0 caso contrario
    output reg [31:0] RetornoSO,   // Retorno para o endereco do SO
    output reg salvarR9,
    output reg [31:0] enderecoR9,
    output reg panic                // Erro fatal, para o processador com mensagem de erro
);

    reg [31:0] contagem = 32'd0;
    reg [31:0] quantum = 32'd50;
    reg [31:0] retorno = 32'shFFFFFFFF;

    always @(negedge clock) begin
        salvarR9 <= 1'b0;

        if (ResetSignal == 1'b1) begin
            contagem <= 32'd0;
            quantum <= 32'd50;
            retorno <= 32'shFFFFFFFF;
            RetornoSO <= 32'shFFFFFFFF;
            enderecoR9 <= 32'd0;
            atualizarR10 <= 1'b0;
            atualizarR11 <= 1'b0;
            panic <= 1'b0;
        end
        else if (HLT == 1'b1) begin
            contagem <= 32'd0; // Reseta a contagem

            // Se HLT tenta retornar para o SO se o retorno for estiver definido
            if (retorno != 32'shFFFFFFFF) begin
                contagem <= 32'b0;
					 retorno <= 32'shFFFFFFFF;

                RetornoSO <= retorno;
                atualizarR10 <= 1'b1; // Precisa mudar (programa terminou)
                atualizarR11 <= 1'b1; // Precisa mudar (programa terminou)
                panic <= 1'b0;
            end
            // Caso contrario, trava o processador
            else begin
                RetornoSO <= 32'shFFFFFFFF;
                atualizarR10 <= 1'b0; // Nao precisa mudar
                atualizarR11 <= 1'b0; // Nao precisa mudar
                panic <= 1'b1;
            end
        end
        // Instrucao para definir o quantum
        else if (SinalMI == 2'b01) begin
            quantum <= Valor;
            contagem <= 32'd0;

            RetornoSO <= 32'shFFFFFFFF;
            atualizarR10 <= 1'b0; // Nao precisa mudar
            atualizarR11 <= 1'b0; // Nao precisa mudar
            panic <= 1'b0;
        end
        // Instrucao para definir o retorno
        else if (SinalMI == 2'b10) begin
            retorno <= EnderecoSO;

            RetornoSO <= 32'shFFFFFFFF;
            atualizarR10 <= 1'b0; // Nao precisa mudar
            atualizarR11 <= 1'b0; // Nao precisa mudar
            panic <= 1'b0;
        end
        else begin  
            // Nao conta quantum para o SO
            if (inReg10 == 32'd0) begin
                contagem <= 32'd0;

                RetornoSO <= 32'shFFFFFFFF;
                atualizarR10 <= 1'b0; // Nao precisa mudar
                atualizarR11 <= 1'b0; // Nao precisa mudar
                panic <= 1'b0;
            end
            else if(TravaPC == 1'b1) begin
                // Mantem a contagem atual
                RetornoSO <= 32'shFFFFFFFF;
                atualizarR10 <= 1'b0; // Nao precisa mudar
                atualizarR11 <= 1'b0; // Nao precisa mudar
                panic <= 1'b0;
            end
            // Conta para o programa
            else if (contagem != quantum - 1) begin
                contagem <= contagem + 1;

                RetornoSO <= 32'shFFFFFFFF;
                atualizarR10 <= 1'b0; // Nao precisa mudar
                atualizarR11 <= 1'b0; // Nao precisa mudar
                panic <= 1'b0;
            end
            // Ao acabar o quantum
            else begin
                contagem <= 32'd0;
                retorno <= 32'shFFFFFFFF;

                RetornoSO <= retorno;
                enderecoR9 <= ProximoPC;
                salvarR9 <= 1'b1;
                atualizarR10 <= 1'b1; // Precisa mudar (estouro de quantum)
                atualizarR11 <= 1'b0; // Nao precisa mudar
                panic <= 1'b0;
            end
        end
    end

endmodule 