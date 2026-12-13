module MADMP (
input clock,
input [31:0] EnderecoVirtual,
input [31:0] Buffer,
input SinalMADMP,
input ResetSignal,

output reg [31:0] EnderecoReal
);

reg [31:0] buffer_reg = 32'd0;

always @(posedge clock) begin
    if (ResetSignal) begin
        buffer_reg <= 32'd0; // Limpa o buffer interno no reset
    end
    else if (SinalMADMP == 1'b1) begin
        buffer_reg <= Buffer; // Atualiza com o novo valor se SinalMADMP for 1
    end
end

always @(*) begin    
    EnderecoReal = EnderecoVirtual + (256 * buffer_reg);
end

endmodule