module Mux_PC(
    input [2:0] SinalMuxPC, // [000] = PC, [001] = J, [010] = Desvio, [011] = JR, [100] = Sava buffer, [101] = Aplica buffer		
    input SD,                 // Sinal da ULA
    input [31:0] PC,
    input [31:0] J,
    input [31:0] Desvio,
    input [31:0] JR,
	 input clock_slow,
    output reg [31:0] Novo_PC
);

reg [31:0] buffer; // Correção da sintaxe de declaração do reg

always @(posedge clock_slow)
begin
    if (SinalMuxPC == 3'b100)
        buffer <= JR;
end

always @(*)
begin
    case(SinalMuxPC)
        3'b000: Novo_PC = PC;
        3'b001: Novo_PC = J;
        3'b010:
        begin
            if(SD == 1'b1) Novo_PC = Desvio;
            else Novo_PC = PC;
        end
        3'b011: Novo_PC = JR;
        3'b100: Novo_PC = PC; // E salva no buffer
        3'b101: Novo_PC = buffer;

        default: Novo_PC = PC;
    endcase
end

endmodule