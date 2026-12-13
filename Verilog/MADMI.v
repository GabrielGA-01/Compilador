	module MADMI (
input [31:0] EnderecoVirtual,
input [31:0] R10,
input [31:0] Buffer,
input [31:0] RetornoSO,
input AplBuf,

output reg [31:0] EnderecoReal
);

reg [31:0] idPrograma;

always @(*) begin
	idPrograma = AplBuf ? Buffer : R10;

	// RetornoSO ja esta em endereco real; o SO usa o intervalo 0..1023.
	if (RetornoSO != 32'hFFFFFFFF)
		EnderecoReal = RetornoSO;
	else if (idPrograma == 32'd0)
		EnderecoReal = EnderecoVirtual;
	else
		EnderecoReal = EnderecoVirtual + 32'd1024 + 32'd256 * (idPrograma - 32'd1);
end

endmodule