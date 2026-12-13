module Banco_de_Registradores #(parameter N = 4) (
    input clock,
    input clock_fast,

    input [5:0] reg_leitura1,
    input [5:0] reg_leitura2,
    input [5:0] reg_escrita,
    input [5:0] reg_especial,

    input [31:0] dado_escrita,
    input [31:0] dado_especial,
    input [31:0] enderecoR9,
    input        salvarR9,
    input [2:0]  SinalBanco,
    input        ResetSignal,

    input atualizarR10,
    input atualizarR11,

    output reg [31:0] saida1,
    output reg [31:0] saida2,
    output [31:0] R10,
    output [31:0] R11,
    output [31:0] saidaBuffer
);

reg [31:0] banco [0:(2**N)-1];
reg [31:0] buffer;

assign R10 = banco[6'd10];
assign R11 = banco[6'd11];
assign saidaBuffer = buffer;

always @(posedge clock) begin
    if (ResetSignal) begin
        banco[6'd0]  <= 32'd0;
        banco[6'd10] <= 32'd0;
        banco[6'd11] <= 32'd0;
        buffer       <= 32'd0;
    end
    else begin
        // R0 permanece sempre em zero
        banco[6'd0] <= 32'd0;

        case (SinalBanco)
            3'b001: begin
                banco[reg_escrita] <= dado_escrita;
            end

            3'b010: begin
                banco[reg_especial] <= dado_especial;
            end

            3'b011: begin
                banco[reg_escrita]  <= dado_escrita;
                banco[reg_especial] <= dado_especial;
            end

            3'b100: begin
                buffer <= banco[reg_leitura1];
            end

            3'b101: begin
                banco[6'd10] <= buffer;
            end

            3'b110: begin
                banco[6'd8] <= dado_escrita;
            end

            default: begin
                // Nenhuma escrita padrao
            end
        endcase

        // Atualizacao externa baseada nos sinais de controle (prioridade alta).
        // Se o sinal for 1, o registrador correspondente e zerado.
        if (atualizarR10 == 1'b1) begin
            banco[6'd10] <= 32'd0;
				buffer <= 32'd0;
		  end

        if (atualizarR11 == 1'b1) begin 
				banco[6'd11] <= 32'd0;
				banco[6'd9] <= 32'd0;		// Ao chegar ao fim do programa limpa o endereço de retorno
		  end
        if (salvarR9)
            banco[6'd9] <= enderecoR9;
    end
end

always @(posedge clock_fast) begin
    saida1 <= banco[reg_leitura1];
    saida2 <= banco[reg_leitura2];
end

endmodule 