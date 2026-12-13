module PC(clock, Novo_Endereco, RetornoSO, HLT, TravaPC, PC, ResetSignal);

input clock;						// Sinal de clock
input [31:0]Novo_Endereco;		// Novo valor do PC
input [31:0]RetornoSO;           // Endereco de retorno solicitado pelo gerenciador
input HLT;							// Sinal de encerrar
input TravaPC;						// Sinal para segurar para ler switches
input ResetSignal;
output reg [31:0]PC;				// Saída do PC

reg aux = 1'b0;

always @(negedge clock)
begin
    if(aux == 1'b0)
    begin
        PC = 32'd0;
        aux = 1'b1;
    end
    else if(ResetSignal)
    begin
        PC = 32'd0;
    end
    else if(RetornoSO != 32'hFFFFFFFF)
    begin
        PC = RetornoSO;
    end
    else if(!HLT & !TravaPC)
    begin
        PC = Novo_Endereco;
    end
end

endmodule 
