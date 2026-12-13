module Processador_Completo (
// Inputs
input clock,                                // Clock do processador
input Destrava,                             // Botão para destravar o PC
input ResetBtn,
input [17:0] Switches_IN,                   // Valor bruto

// Outputs
output Led_IN,
output Led_OUT,
output [6:0] Display_0,
output [6:0] Display_1,
output [6:0] Display_2,
output [6:0] Display_3,
output [6:0] Display_4,
output [6:0] Display_5,
output [6:0] Display_6,
output [6:0] Display_7,

output [7:0] LCD_DATA,
output LCD_RS,
output LCD_E,
output LCD_RW,
output LCD_ON
);

// Módulo de entrada e saída
wire TravaPC;
wire [31:0] Switches;                       // Valor já extendido   // Entradas e saídas do banco  
wire ResetSignal;
wire [5:0] reg_leitura1;                    // Endereço do registrador 1  
wire [5:0] reg_leitura2;                    // Endereço do registrador 2  
wire [5:0] reg_escrita;                     // Endereço de escrita  
wire [5:0] reg_especial;                    // Endereço de escrita especial  
wire [31:0] saida1;                         // Valor do primeiro registrador lido  
wire [31:0] saida2;                         // Valor do segundo registrador lido  
wire [31:0] reg10;
wire [31:0] saidaBuffer;                    // Fio para a saída do buffer do banco

// Fios do Gerenciador de Interrupcao
wire atualizarR10;
wire atualizarR11;
wire salvarR9;
wire [31:0] enderecoR9;
wire panic_gerenciador;

// Modulo interrupcao
wire [31:0] RetornoSO;

// Imediato 
wire [31:0] Imediato;                       // Imediato  

// Entradas e saídas para ULA 
wire [31:0] SL;                             // Saida padrão  
wire SD;                                    // Saida para desvio  

// Atualização do PC 
wire [31:0] Velho_PC;                       // PC atual  
wire [31:0] PC;                             // PC incrementado  
wire [31:0] Novo_PC;                        // Valor pelo qual o PC será atualizado  
wire [31:0] EnderecoReal;              // Endereco de acesso a memoria de instrucoes
wire [31:0] Desvio;                         // PC + imediato  

// Escrita padrão 
wire [31:0] saida_MEM;                     // Saída da memória  
wire [31:0] SE;                             // Dado escrita  

// Escrita especial 
wire [31:0] RPI_Dec;                        // Usado pelo pop  
wire [31:0] SEE;                        // Dado especial  

// Campos da instrução 
wire [5:0] Opcode;
wire [25:0] Operandos;  

// Sinais de controle 
wire HLT;
wire RegULA;                                // Registrador para ULA  
wire SinalMemoria;                        // Controla escrita  
wire [2:0] SinalMES;                     // [10] = OUT, [01] = IN, [00] = default  
wire [2:0] SinalBanco;                // [00] = sem escrita, [01] = escrita padrao, [10] = escrita especial, [11] = ambos  
wire [1:0] SinalMuxE;                    // [00] = Switches, [01] = ULA, [10] = Memoria  
wire [1:0] SinalMuxEE;                // [00] = RAL, [01] = Push, [10] = Pop  
wire [2:0] SinalMuxPC;                // [00] = PC, [01] = J, [10] = Desvio, [11] = JR  
wire [2:0] SinalGEN;                    // Numero do formato menos 1  
wire [4:0] SinalULA;                    // Código de operacao da ULA
wire SinalMADMP;                          // Sinal de controle vindo da Unidade de Controle
wire [1:0] SinalMI;								// Sinal para definir quantum (01) ou salvar endereço de retorno SO (10)

// Conexões com a ULA
wire [31:0] EA;
wire [31:0] EB;

reg [24:0] Contador;
reg [24:0] Contador_fast;
reg clock_slow;
reg clock_fast;

always @(posedge clock)
    begin
        if (Contador < 25'd49) Contador <= Contador + 25'd1;
        else Contador <= 25'd0;
        
        if (Contador > 25'd24) clock_slow <= 1'b1;
        else clock_slow <= 1'b0;
        
        if (Contador_fast < 25'd9) Contador_fast <= Contador_fast + 25'd1;
        else Contador_fast <= 25'd0;
        
        if (Contador_fast > 25'd4) clock_fast <= 1'b1;
        else clock_fast <= 1'b0;
    end

Unidade_de_Controle u_uc (
    .Opcode(Opcode),
    .HLT(HLT),
    .RegULA(RegULA),
    .SinalMemoria(SinalMemoria),
    .SinalMES(SinalMES),
    .SinalBanco(SinalBanco),
    .SinalMuxE(SinalMuxE),
    .SinalMuxEE(SinalMuxEE),
    .SinalMuxPC(SinalMuxPC),
    .SinalGEN(SinalGEN),
    .SinalULA(SinalULA),
    .SinalMADMP(SinalMADMP),
    .SinalMI(SinalMI)
);

reg hlt_d;
always @(posedge clock) hlt_d <= HLT;
wire HLT_estavel = HLT & hlt_d;   // use no lugar de HLT dentro do if

// Instância do Gerenciador de Interrupção
gerenciador_de_interrupcao u_gerenciador_interrupcao (
    .Valor(SE),                     // Valor vem da saída do mux escrita
    .EnderecoSO(PC),                // Endereço salvo pelo comando de retorno ao SO
    .ProximoPC(Novo_PC),       // Próxima instrução, incluindo o destino de desvios
    .HLT(HLT_estavel),
    .TravaPC(TravaPC),
    .SinalMI(SinalMI),
    .clock(clock_slow),
    .ResetSignal(ResetSignal),
    .inReg10(reg10),                // inReg10 vem do R10 do banco
    .atualizarR10(atualizarR10),
    .atualizarR11(atualizarR11),
    .RetornoSO(RetornoSO), // Deixado sem conexão principal por enquanto
    .salvarR9(salvarR9),
    .enderecoR9(enderecoR9),
    .panic(panic_gerenciador)       // Deixado sem conexão principal por enquanto
);

// Atualização do PC
PC u_pc (
    .clock(clock_slow),
    .Novo_Endereco(Novo_PC),
    .RetornoSO(RetornoSO),
    .HLT(HLT),
    .TravaPC(TravaPC),
    .ResetSignal(ResetSignal),
    .PC(Velho_PC)
);

Memoria_Instrucoes u_rom (
    .clock(clock_slow),
    .PC(EnderecoReal),
    .Opcode(Opcode),
    .Operandos(Operandos)
);

assign Led_IN = (SinalMES == 3'b001);
assign Led_OUT = (SinalMES == 3'b010);

Gerenciador_de_Entrada u_gen (
    .SinalGEN(SinalGEN),
    .Operandos(Operandos),
    .L1(reg_leitura1),
    .L2(reg_leitura2),
    .E1(reg_escrita),
    .E2(reg_especial),
    .Imediato(Imediato)
);

// Incrementa o PC
Add1 u_add1 (
    .entrada(Velho_PC),
    .saida(PC)
);

// Calcula o desvio
Adder u_add_dev (
    .entrada1(PC),
    .entrada2(Imediato),
    .saida(Desvio)
);

// Mux do PC
Mux_PC u_mux_pc (
    .SinalMuxPC(SinalMuxPC),    // Sinal de controle
    .SD(SD),
    .PC(PC),                    // Caso vá fazer PC+1
    .J(Imediato),                // Usa o imediato para jmp
    .Desvio(Desvio),                // Desvio calculado com PC+1+Imediato
    .JR(saida1),                // Primeiro registrador lido
    .Novo_PC(Novo_PC),                // Valor para atualizar o PC
    .clock_slow(clock_slow)
);

// Envia os dados para o banco
Banco_de_Registradores #(.N(4)) u_breg (
    .clock(clock_slow),      
    .clock_fast(clock_fast),
    .reg_leitura1(reg_leitura1), 
    .reg_leitura2(reg_leitura2), 
    .reg_escrita(reg_escrita), 
    .reg_especial(reg_especial), 
    .dado_escrita(SE),                         // Saída do mux de escrita
    .dado_especial(SEE),                     // Saída do mux de escrita especial
    .enderecoR9(enderecoR9),
    .salvarR9(salvarR9),
    .SinalBanco(SinalBanco), 
    .atualizarR10(atualizarR10),             // Conectado ao gerenciador
    .atualizarR11(atualizarR11),             // Conectado ao gerenciador
    .saida1(saida1), 
    .saida2(saida2),
    .R10(reg10),
    .ResetSignal(ResetSignal),
    .saidaBuffer(saidaBuffer)                 // Saída do buffer adicionada
);

// Atribui os valores de entrada para ULA
assign EA = saida1; 

// Segunda entrada vem ou da saida2 ou do imediato
Mux2 u_mux_eb (
    .E1(saida2), 
    .E2(Imediato), 
    .S(EB), 
    .Sinal(RegULA)
);

// Envia os dados para ULA
ULA u_ula (
    .EA(EA), 
    .EB(EB), 
    .SinalULA(SinalULA), 
    .SL(SL), 
    .SD(SD)
);

// Decrementa o endereço da pilha
Sub1 u_sub1 (
    .entrada(SL),
    .saida(RPI_Dec)
);

// Mux de escrita especial
Mux_Escrita_Especial u_mux_ee (
    .SinalMuxEE(SinalMuxEE),        
    .RAL(PC),                    // Usado no JAL
    .Push(SL),                        // Operações push. RPI incrementa    
    .Pop(RPI_Dec),                    // Operações pop. RPI Decrementa
    .SEE(SEE)
);

wire [31:0] EnderecoReal_RAM; // Fio para o endereço real destinado à RAM

// Memoria principal
Memoria_Principal u_ram (
    .clock(clock_slow),
    .END(EnderecoReal_RAM),          // Endereço traduzido pelo MADMP
    .dado_escrita(saida2),             // Segunda leitura do banco
    .SinalMemoria(SinalMemoria),
    .saida(saida_MEM)
);

// Mux de escrita
Mux_Escrita u_mux_e (
    .SinalMuxE(SinalMuxE),
    .Switches(Switches),
    .ULA(SL),
    .Memoria(saida_MEM),
    .SE(SE)
);

// Módulo de entrada e saída
Modulo_Entrada_E_Saida u_io (
    .clock(clock_slow),
    .clock_fast(clock_fast),
    .SinalMES(SinalMES),
    .Display_IN(saida1),
    .NumMsg(saida2),
    .panic(panic_gerenciador),
    .Switches_IN(Switches_IN),
    .Switches_OUT(Switches),
    .Destrava(Destrava),
    .ResetBtn(ResetBtn),
    .TravaPC(TravaPC),
    .ResetSignal(ResetSignal),
    .Display_0(Display_0),
    .Display_1(Display_1),
    .Display_2(Display_2),
    .Display_3(Display_3),
    .Display_4(Display_4),
    .Display_5(Display_5),
    .Display_6(Display_6),
    .Display_7(Display_7),
    .LCD_DATA(LCD_DATA),
    .LCD_RS(LCD_RS),
    .LCD_E(LCD_E),
    .LCD_RW(LCD_RW),
    .LCD_ON(LCD_ON)
);

MADMI u_madmi (
    .EnderecoVirtual(Velho_PC),
    .R10(reg10),
    .RetornoSO(RetornoSO),
    .EnderecoReal(EnderecoReal),
	 .AplBuf(SinalBanco == 3'b101),
	 .Buffer(saidaBuffer)
);

// Instância do MADMP atualizada com o ResetSignal
MADMP u_madmp (
    .clock(clock_slow),
    .EnderecoVirtual(SL),               // SL da ULA entra como Endereço Virtual
    .Buffer(saidaBuffer),               // Buffer do banco de registradores
    .SinalMADMP(SinalMADMP),          // Sinal de controle conectado
    .ResetSignal(ResetSignal),          // Signal de reset conectado ao MADMP
    .EnderecoReal(EnderecoReal_RAM)   // Endereço real que vai alimentar a RAM
);

endmodule