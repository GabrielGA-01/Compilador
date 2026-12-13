module Modulo_Entrada_E_Saida(
    input clock,               // Clock de 1 MHz
    input clock_fast,          // Clock de 5 MHz

    input [2:0] SinalMES,      // [001]=IN, [010]=OUT, [011]=LB, [100]=LBL, [101]=LCD

    input [31:0] Display_IN,
    input [31:0] NumMsg,
    input panic,

    input [17:0] Switches_IN,

    output reg [31:0] Switches_OUT,

    input Destrava,
    output reg TravaPC,

    input ResetBtn,
    output ResetSignal,

    // Sinais dos displays de 7 segmentos
    output [6:0] Display_0,
    output [6:0] Display_1,
    output [6:0] Display_2,
    output [6:0] Display_3,
    output [6:0] Display_4,
    output [6:0] Display_5,
    output [6:0] Display_6,
    output [6:0] Display_7,

    // Sinais do LCD 16x2
    output reg [7:0] LCD_DATA,
    output reg LCD_RS,
    output reg LCD_E,
    output LCD_RW,
    output LCD_ON,
    output LCD_BLON
);

assign LCD_ON   = 1'b1;
assign LCD_BLON = 1'b1;
assign LCD_RW   = 1'b0;

// -----------------------------------------------------------------------------
// Módulo de entrada
// -----------------------------------------------------------------------------
reg Controle0 = 1'b0;
reg [21:0] Contador0 = 22'd0;
reg Controle3 = 1'b0;
reg [21:0] Contador3 = 22'd0;
reg [31:0] bufferInput = 32'hFFFFFFFF;

always @(posedge clock) begin
    if (Destrava == 1'b1)
        Contador0 <= 22'd0;
    else if (Contador0 < 22'd60_000)
        Contador0 <= Contador0 + 22'd1;

    if (Contador0 == 22'd50_000)
        Controle0 <= 1'b1;
    else
        Controle0 <= 1'b0;

    if (ResetBtn == 1'b1)
        Contador3 <= 22'd0;
    else if (Contador3 < 22'd60_000)
        Contador3 <= Contador3 + 22'd1;

    if (Contador3 == 22'd50_000)
        Controle3 <= 1'b1;
    else
        Controle3 <= 1'b0;

    if (SinalMES == 3'b001)
        bufferInput <= {{14{Switches_IN[17]}}, Switches_IN[17:0]};
    else if (SinalMES == 3'b100)
        bufferInput <= 32'hFFFFFFFF;
end

assign ResetSignal = Controle3;

// -----------------------------------------------------------------------------
// Módulo de saída dos displays de 7 segmentos
// -----------------------------------------------------------------------------
reg [31:0] reg_out = 32'd0;
reg aux = 1'b1;

always @(posedge clock_fast) begin
    if (aux == 1'b0) begin
        reg_out <= 32'b0;
        aux <= 1'b1;
    end
    else begin
        if (SinalMES == 3'b010)
            reg_out <= Display_IN;
        else if (SinalMES == 3'b001)
            reg_out <= {14'b0, Switches_IN};
    end
end

// -----------------------------------------------------------------------------
// Controle combinacional de Switches_OUT
// -----------------------------------------------------------------------------
always @(*) begin
    if (SinalMES == 3'b001)
        Switches_OUT = {{14{Switches_IN[17]}}, Switches_IN[17:0]};
    else if ((SinalMES == 3'b011) || (SinalMES == 3'b100))
        Switches_OUT = bufferInput;
    else
        Switches_OUT = 32'b0;
end

// -----------------------------------------------------------------------------
// Displays de 7 segmentos
// -----------------------------------------------------------------------------
reg [3:0] d0, d1, d2, d3, d4, d5, d6, d7;

always @(posedge clock_fast) begin
    d0 = reg_out % 10;
    d1 = (reg_out / 10) % 10;
    d2 = (reg_out / 100) % 10;
    d3 = (reg_out / 1000) % 10;
    d4 = (reg_out / 10000) % 10;
    d5 = (reg_out / 100000) % 10;
    d6 = (reg_out / 1000000) % 10;
    d7 = (reg_out / 10000000) % 10;
end

Decodificador_BCD dec0(.bcd(d0), .seg(Display_0));
Decodificador_BCD dec1(.bcd(d1), .seg(Display_1));
Decodificador_BCD dec2(.bcd(d2), .seg(Display_2));
Decodificador_BCD dec3(.bcd(d3), .seg(Display_3));
Decodificador_BCD dec4(.bcd(d4), .seg(Display_4));
Decodificador_BCD dec5(.bcd(d5), .seg(Display_5));
Decodificador_BCD dec6(.bcd(d6), .seg(Display_6));
Decodificador_BCD dec7(.bcd(d7), .seg(Display_7));

// -----------------------------------------------------------------------------
// Máquina de estados e geração dos caracteres do LCD
// -----------------------------------------------------------------------------
localparam [5:0] MSG_IDLE = 6'd38;

reg [5:0] step = MSG_IDLE;
reg [31:0] msg_atual = 32'd0;
reg [31:0] val_atual = 32'd0;

// Última mensagem efetivamente iniciada no LCD
reg [31:0] ultima_msg_escrita = 32'hFFFFFFFF;
reg [31:0] ultimo_val_escrito = 32'hFFFFFFFF;

reg rs_atual;
reg [7:0] data_atual;
reg delay_longo_atual;

function [7:0] to_ascii;
    input [3:0] digit;
    begin
        to_ascii = 8'h30 + digit;
    end
endfunction

function [7:0] get_msg_char;
    input [31:0] msg_id;
    input [4:0] idx;
    input [31:0] val;
    reg [3:0] dezena;
    reg [3:0] unidade;
    begin
        dezena  = (val / 10) % 10;
        unidade = val % 10;

        case (msg_id)
            // Código 0: Opções de execução do usuário (2 Linhas)
            32'd0: begin
                case (idx)
                    0:  get_msg_char = "0"; 1:  get_msg_char = "="; 2:  get_msg_char = "P"; 3:  get_msg_char = " ";
                    4:  get_msg_char = "1"; 5:  get_msg_char = "="; 6:  get_msg_char = "M"; 7:  get_msg_char = "P";
                    8:  get_msg_char = " "; 9:  get_msg_char = "2"; 10: get_msg_char = "="; 11: get_msg_char = "E";
                    16: get_msg_char = "3"; 17: get_msg_char = "="; 18: get_msg_char = "D"; 19: get_msg_char = " ";
                    20: get_msg_char = "4"; 21: get_msg_char = "="; 22: get_msg_char = "C";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 1: Digite o numero do programa (2 Linhas)
            32'd1: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "o";
                    8:  get_msg_char = " "; 9:  get_msg_char = "n"; 10: get_msg_char = "u"; 11: get_msg_char = "m";
                    12: get_msg_char = "e"; 13: get_msg_char = "r"; 14: get_msg_char = "o";
                    16: get_msg_char = "d"; 17: get_msg_char = "o"; 18: get_msg_char = " "; 19: get_msg_char = "p";
                    20: get_msg_char = "r"; 21: get_msg_char = "o"; 22: get_msg_char = "g"; 23: get_msg_char = "r";
                    24: get_msg_char = "a"; 25: get_msg_char = "m"; 26: get_msg_char = "a";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 2: Digite quantos programas (2 Linhas)
            32'd2: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "q";
                    8:  get_msg_char = "u"; 9:  get_msg_char = "a"; 10: get_msg_char = "n"; 11: get_msg_char = "t";
                    12: get_msg_char = "o"; 13: get_msg_char = "s";
                    16: get_msg_char = "p"; 17: get_msg_char = "r"; 18: get_msg_char = "o"; 19: get_msg_char = "g";
                    20: get_msg_char = "r"; 21: get_msg_char = "a"; 22: get_msg_char = "m"; 23: get_msg_char = "a";
                    24: get_msg_char = "s";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 3: Digite os numeros dos progs (2 Linhas)
            32'd3: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "o";
                    8:  get_msg_char = "s"; 9:  get_msg_char = " "; 10: get_msg_char = "n"; 11: get_msg_char = "u";
                    12: get_msg_char = "m"; 13: get_msg_char = "e"; 14: get_msg_char = "-"; 15: get_msg_char = " ";
                    16: get_msg_char = "r"; 17: get_msg_char = "o"; 18: get_msg_char = "s"; 19: get_msg_char = " ";
                    20: get_msg_char = "d"; 21: get_msg_char = "o"; 22: get_msg_char = "s"; 23: get_msg_char = " ";
                    24: get_msg_char = "p"; 25: get_msg_char = "r"; 26: get_msg_char = "o"; 27: get_msg_char = "g";
                    28: get_msg_char = "s"; 29: get_msg_char = " "; 30: get_msg_char = " "; 31: get_msg_char = " ";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 4: Executando P[número] (Única linha)
            32'd4: begin 
                case (idx)
                    0: get_msg_char = "E"; 1: get_msg_char = "x"; 2: get_msg_char = "e"; 3: get_msg_char = "c";
                    4: get_msg_char = " "; 5: get_msg_char = "P"; 6: get_msg_char = "[";
                    7: get_msg_char = to_ascii(dezena); 8: get_msg_char = to_ascii(unidade);
                    9: get_msg_char = "]";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 5: Input P[número] (Única linha)
            32'd5: begin 
                case (idx)
                    0: get_msg_char = "I"; 1: get_msg_char = "n"; 2: get_msg_char = "p"; 3: get_msg_char = "u";
                    4: get_msg_char = "t"; 5: get_msg_char = " "; 6: get_msg_char = "P"; 7: get_msg_char = "[";
                    8: get_msg_char = to_ascii(dezena); 9: get_msg_char = to_ascii(unidade);
                    10: get_msg_char = "]";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 6: Output P[número] (Única linha)
            32'd6: begin 
                case (idx)
                    0: get_msg_char = "O"; 1: get_msg_char = "u"; 2: get_msg_char = "t"; 3: get_msg_char = "p";
                    4: get_msg_char = "u"; 5: get_msg_char = "t"; 6: get_msg_char = " "; 7: get_msg_char = "P";
                    8: get_msg_char = "["; 9: get_msg_char = to_ascii(dezena); 10: get_msg_char = to_ascii(unidade);
                    11: get_msg_char = "]";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 7: Esperando (Única linha)
            32'd7: begin 
                case (idx)
                    0: get_msg_char = "E"; 1: get_msg_char = "s"; 2: get_msg_char = "p"; 3: get_msg_char = "e";
                    4: get_msg_char = "r"; 5: get_msg_char = "a"; 6: get_msg_char = "n"; 7: get_msg_char = "d";
                    8: get_msg_char = "o";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 8: P[número] não encontrado (2 Linhas)
            32'd8: begin
                case (idx)
                    0: get_msg_char = "P"; 1: get_msg_char = "["; 
                    2: get_msg_char = to_ascii(dezena); 3: get_msg_char = to_ascii(unidade); 
                    4: get_msg_char = "]";
                    5: get_msg_char = " "; 6: get_msg_char = "n"; 7: get_msg_char = "a"; 8: get_msg_char = "o";
                    16: get_msg_char = "e"; 17: get_msg_char = "n"; 18: get_msg_char = "c"; 19: get_msg_char = "o";
                    20: get_msg_char = "n"; 21: get_msg_char = "t"; 22: get_msg_char = "r"; 23: get_msg_char = "a";
                    24: get_msg_char = "d"; 25: get_msg_char = "o";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 9: P[número] já existe (2 Linhas)
            32'd9: begin
                case (idx)
                    0: get_msg_char = "P"; 1: get_msg_char = "["; 
                    2: get_msg_char = to_ascii(dezena); 3: get_msg_char = to_ascii(unidade); 
                    4: get_msg_char = "]";
                    5: get_msg_char = " "; 6: get_msg_char = "j"; 7: get_msg_char = "a"; 
                    8: get_msg_char = " "; 9: get_msg_char = "e"; 10: get_msg_char = "x"; 
                    11: get_msg_char = "i"; 12: get_msg_char = "s"; 13: get_msg_char = "t"; 14: get_msg_char = "e";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 10: P[número] salvo (2 Linhas)
            32'd10: begin
                case (idx)
                    0: get_msg_char = "P"; 1: get_msg_char = "["; 
                    2: get_msg_char = to_ascii(dezena); 3: get_msg_char = to_ascii(unidade); 
                    4: get_msg_char = "]";
                    5: get_msg_char = " "; 6: get_msg_char = "s"; 7: get_msg_char = "a"; 8: get_msg_char = "l";
                    9: get_msg_char = "v"; 10: get_msg_char = "o";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 11: P[número] chegou ao fim (2 Linhas)
            32'd11: begin
                case (idx)
                    0: get_msg_char = "P"; 1: get_msg_char = "["; 
                    2: get_msg_char = to_ascii(dezena); 3: get_msg_char = to_ascii(unidade); 
                    4: get_msg_char = "]";
                    5: get_msg_char = " "; 6: get_msg_char = "f"; 7: get_msg_char = "i"; 8: get_msg_char = "m";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 12: erro fatal do processador (segunda linha em branco)
            32'd12: begin
                case (idx)
                    0: get_msg_char = "E"; 1: get_msg_char = "R"; 2: get_msg_char = "R"; 3: get_msg_char = "O";
                    4: get_msg_char = " "; 5: get_msg_char = "-"; 6: get_msg_char = " ";
                    7: get_msg_char = "P"; 8: get_msg_char = "A"; 9: get_msg_char = "N";
                    10: get_msg_char = "I"; 11: get_msg_char = "C";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 13: Digite o num / para deletar
            32'd13: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "o";
                    8:  get_msg_char = " "; 9:  get_msg_char = "n"; 10: get_msg_char = "u"; 11: get_msg_char = "m";
                    16: get_msg_char = "p"; 17: get_msg_char = "a"; 18: get_msg_char = "r"; 19: get_msg_char = "a";
                    20: get_msg_char = " "; 21: get_msg_char = "d"; 22: get_msg_char = "e"; 23: get_msg_char = "l";
                    24: get_msg_char = "e"; 25: get_msg_char = "t"; 26: get_msg_char = "a"; 27: get_msg_char = "r";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 14: P[numero] deletado (COM NÚMERO)
            32'd14: begin
                case (idx)
                    0: get_msg_char = "P"; 1: get_msg_char = "[";
                    2: get_msg_char = to_ascii(dezena); 3: get_msg_char = to_ascii(unidade);
                    4: get_msg_char = "]"; 5: get_msg_char = " "; 6: get_msg_char = "d"; 7: get_msg_char = "e";
                    8: get_msg_char = "l"; 9: get_msg_char = "e"; 10: get_msg_char = "t"; 11: get_msg_char = "a";
                    12: get_msg_char = "d"; 13: get_msg_char = "o";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 15: Digite o num / para renomear
            32'd15: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "o";
                    8:  get_msg_char = " "; 9:  get_msg_char = "n"; 10: get_msg_char = "u"; 11: get_msg_char = "m";
                    16: get_msg_char = "p"; 17: get_msg_char = "a"; 18: get_msg_char = "r"; 19: get_msg_char = "a";
                    20: get_msg_char = " "; 21: get_msg_char = "r"; 22: get_msg_char = "e"; 23: get_msg_char = "n";
                    24: get_msg_char = "o"; 25: get_msg_char = "m"; 26: get_msg_char = "e"; 27: get_msg_char = "a";
                    28: get_msg_char = "r";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 16: Digite o num / para o novo
            32'd16: begin
                case (idx)
                    0:  get_msg_char = "D"; 1:  get_msg_char = "i"; 2:  get_msg_char = "g"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "t"; 5:  get_msg_char = "e"; 6:  get_msg_char = " "; 7:  get_msg_char = "o";
                    8:  get_msg_char = " "; 9:  get_msg_char = "n"; 10: get_msg_char = "u"; 11: get_msg_char = "m";
                    16: get_msg_char = "p"; 17: get_msg_char = "a"; 18: get_msg_char = "r"; 19: get_msg_char = "a";
                    20: get_msg_char = " "; 21: get_msg_char = "o"; 22: get_msg_char = " "; 23: get_msg_char = "n";
                    24: get_msg_char = "o"; 25: get_msg_char = "v"; 26: get_msg_char = "o";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 17: Antigo: P[número] (COM NÚMERO)
            32'd17: begin
                case (idx)
                    0:  get_msg_char = "A"; 1:  get_msg_char = "n"; 2:  get_msg_char = "t"; 3:  get_msg_char = "i";
                    4:  get_msg_char = "g"; 5:  get_msg_char = "o"; 6:  get_msg_char = ":"; 7:  get_msg_char = " ";
                    8:  get_msg_char = "P"; 9:  get_msg_char = "[";
                    10: get_msg_char = to_ascii(dezena); 11: get_msg_char = to_ascii(unidade);
                    12: get_msg_char = "]";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 18: Novo: P[número] (COM NÚMERO)
            32'd18: begin
                case (idx)
                    0:  get_msg_char = "N"; 1:  get_msg_char = "o"; 2:  get_msg_char = "v"; 3:  get_msg_char = "o";
                    4:  get_msg_char = ":"; 5:  get_msg_char = " "; 6:  get_msg_char = "P"; 7:  get_msg_char = "[";
                    8:  get_msg_char = to_ascii(dezena); 9:  get_msg_char = to_ascii(unidade);
                    10: get_msg_char = "]";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 19: Operação cancelada
            32'd19: begin
                case (idx)
                    0:  get_msg_char = "O"; 1:  get_msg_char = "p"; 2:  get_msg_char = "e"; 3:  get_msg_char = "r";
                    4:  get_msg_char = "a"; 5:  get_msg_char = "c"; 6:  get_msg_char = "a"; 7:  get_msg_char = "o";
                    16: get_msg_char = "c"; 17: get_msg_char = "a"; 18: get_msg_char = "n"; 19: get_msg_char = "c";
                    20: get_msg_char = "e"; 21: get_msg_char = "l"; 22: get_msg_char = "a"; 23: get_msg_char = "d";
                    24: get_msg_char = "a";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 20: O numero deve ser maior que 0
            32'd20: begin
                case (idx)
                    0:  get_msg_char = "O"; 1:  get_msg_char = " "; 2:  get_msg_char = "n"; 3:  get_msg_char = "u";
                    4:  get_msg_char = "m"; 5:  get_msg_char = "e"; 6:  get_msg_char = "r"; 7:  get_msg_char = "o";
                    8:  get_msg_char = " "; 9:  get_msg_char = "d"; 10: get_msg_char = "e"; 11: get_msg_char = "v";
                    12: get_msg_char = "e";
                    16: get_msg_char = "s"; 17: get_msg_char = "e"; 18: get_msg_char = "r"; 19: get_msg_char = " ";
                    20: get_msg_char = "m"; 21: get_msg_char = "a"; 22: get_msg_char = "i"; 23: get_msg_char = "o";
                    24: get_msg_char = "r"; 25: get_msg_char = " "; 26: get_msg_char = "q"; 27: get_msg_char = "u";
                    28: get_msg_char = "e"; 29: get_msg_char = " "; 30: get_msg_char = "0";
                    default: get_msg_char = 8'h20;
                endcase
            end

            // Código 21: Ja existe um programa com o nome
            32'd21: begin
                case (idx)
                    0:  get_msg_char = "J"; 1:  get_msg_char = "a"; 2:  get_msg_char = " "; 3:  get_msg_char = "e";
                    4:  get_msg_char = "x"; 5:  get_msg_char = "i"; 6:  get_msg_char = "s"; 7:  get_msg_char = "t";
                    8:  get_msg_char = "e"; 9:  get_msg_char = " "; 10: get_msg_char = "u"; 11: get_msg_char = "m";
                    16: get_msg_char = "p"; 17: get_msg_char = "r"; 18: get_msg_char = "o"; 19: get_msg_char = "g";
                    20: get_msg_char = "r"; 21: get_msg_char = "a"; 22: get_msg_char = "m"; 23: get_msg_char = "a";
                    default: get_msg_char = 8'h20;
                endcase
            end

            default: get_msg_char = 8'h20;
        endcase
    end
endfunction

// Decodificador combinacional dos passos da transação LCD.
always @(*) begin
    rs_atual          = 1'b0;
    data_atual        = 8'h00;
    delay_longo_atual = 1'b0;

    case (step)
        6'd0: begin
            data_atual = 8'h38;        // Function Set
        end
        6'd1: begin
            data_atual = 8'h0C;        // Display ON, cursor OFF
        end
        6'd2: begin
            data_atual        = 8'h01; // Clear Display
            delay_longo_atual = 1'b1;
        end
        6'd3: begin
            data_atual = 8'h06;        // Entry Mode Set
        end
        6'd4: begin
            data_atual = 8'h80;        // Início da linha 1
        end
        6'd5, 6'd6, 6'd7, 6'd8,
        6'd9, 6'd10, 6'd11, 6'd12,
        6'd13, 6'd14, 6'd15, 6'd16,
        6'd17, 6'd18, 6'd19, 6'd20: begin
            // Mensagens 5 e 6 não alteram a linha 1.
            if ((msg_atual != 32'd5) && (msg_atual != 32'd6)) begin
                rs_atual   = 1'b1;
                data_atual = get_msg_char(msg_atual, step - 6'd5, val_atual);
            end
        end
        6'd21: begin
            data_atual = 8'hC0;        // Início da linha 2
        end
        6'd22, 6'd23, 6'd24, 6'd25,
        6'd26, 6'd27, 6'd28, 6'd29,
        6'd30, 6'd31, 6'd32, 6'd33,
        6'd34, 6'd35, 6'd36, 6'd37: begin
            if ((msg_atual == 32'd5) || (msg_atual == 32'd6)) begin
                // Mensagens 5 e 6 são exclusivas da linha 2 e começam no índice 0
                rs_atual   = 1'b1;
                data_atual = get_msg_char(msg_atual, step - 6'd22, val_atual);
            end
            else if ((msg_atual != 32'd4) && (msg_atual != 32'd7)) begin
                // Para as demais mensagens, imprime a segunda metade (índices 16 a 31) ou espaços
                rs_atual   = 1'b1;
                data_atual = get_msg_char(msg_atual, (step - 6'd22) + 16, val_atual);
            end
            else begin
                // Mensagens 4 e 7 deixam a linha 2 em branco
                rs_atual   = 1'b1;
                data_atual = 8'h20;
            end
        end
        default: begin
            rs_atual   = 1'b0;
            data_atual = 8'h00;
        end
    endcase
end

// -----------------------------------------------------------------------------
// Sincronização dos comandos e dos dados do LCD
// -----------------------------------------------------------------------------
reg [2:0]  sinal_mes_sync1 = 3'b000;
reg [2:0]  sinal_mes_sync2 = 3'b000;
reg [2:0]  sinal_mes_anterior = 3'b000;

reg [31:0] num_msg_sync1 = 32'd0;
reg [31:0] num_msg_sync2 = 32'd0;
reg [31:0] display_in_sync1 = 32'd0;
reg [31:0] display_in_sync2 = 32'd0;
reg panic_sync1 = 1'b0;
reg panic_sync2 = 1'b0;
reg reset_sync1 = 1'b0;
reg reset_sync2 = 1'b0;

always @(posedge clock_fast) begin
    sinal_mes_sync1    <= SinalMES;
    sinal_mes_sync2    <= sinal_mes_sync1;
    sinal_mes_anterior <= sinal_mes_sync2;

    num_msg_sync1      <= NumMsg;
    num_msg_sync2      <= num_msg_sync1;
    display_in_sync1   <= Display_IN;
    display_in_sync2   <= display_in_sync1;
    panic_sync1        <= panic;
    panic_sync2        <= panic_sync1;
    reset_sync1        <= ResetSignal;
    reset_sync2        <= reset_sync1;
end

// -----------------------------------------------------------------------------
// Controle do LCD
// -----------------------------------------------------------------------------
localparam FASE_POWERUP = 3'd0;
localparam FASE_SETUP   = 3'd1;
localparam FASE_EN_HIGH = 3'd2;
localparam FASE_EN_LOW  = 3'd3;
localparam FASE_WAIT    = 3'd4;
localparam FASE_IDLE    = 3'd5;

reg [2:0] fase = FASE_POWERUP;
reg [21:0] contador = 22'd0;
reg lcd_inicializado = 1'b0;
reg pedido_lcd = 1'b0;
reg panic_exibido = 1'b0;
reg reset_sync_anterior = 1'b0;
reg reset_pendente = 1'b0;

localparam integer DELAY_POWERUP = 2_000_000;
localparam integer DELAY_LONG    =    80_000;
localparam integer DELAY_SHORT   =     3_000;
localparam integer EN_PULSE_LEN  =        30;

always @(*) begin
    if ((SinalMES == 3'b101) && (step != MSG_IDLE))
        TravaPC = 1'b1;
    else if (((SinalMES == 3'b001) || (SinalMES == 3'b010)) && !Controle0)
        TravaPC = 1'b1;
    else
        TravaPC = 1'b0;
end

always @(posedge clock_fast) begin
    reset_sync_anterior <= reset_sync2;
    if (reset_sync2 && !reset_sync_anterior)
        reset_pendente <= 1'b1;

    if (!panic_sync2)
        panic_exibido <= 1'b0;

    if (panic_sync2) begin
        pedido_lcd <= 1'b0;
    end
    else if (sinal_mes_sync2 != 3'b101) begin
        pedido_lcd <= 1'b0;
    end
    else begin
        if (sinal_mes_anterior != 3'b101)
            pedido_lcd <= 1'b1;
    end

    case (fase)
        FASE_POWERUP: begin
            LCD_E <= 1'b0;

            if (contador >= DELAY_POWERUP) begin
                contador         <= 22'd0;
                fase             <= FASE_SETUP;
                step             <= 6'd0;
                lcd_inicializado <= 1'b1;
            end
            else begin
                contador <= contador + 22'd1;
            end
        end

        FASE_SETUP: begin
            LCD_RS   <= rs_atual;
            LCD_DATA <= data_atual;
            LCD_E    <= 1'b0;
            contador <= 22'd0;
            fase     <= FASE_EN_HIGH;
        end

        FASE_EN_HIGH: begin
            LCD_E <= 1'b1;

            if (contador >= EN_PULSE_LEN) begin
                contador <= 22'd0;
                fase     <= FASE_EN_LOW;
            end
            else begin
                contador <= contador + 22'd1;
            end
        end

        FASE_EN_LOW: begin
            LCD_E    <= 1'b0;
            contador <= 22'd0;
            fase     <= FASE_WAIT;
        end

        FASE_WAIT: begin
            if (contador >= (delay_longo_atual ? DELAY_LONG : DELAY_SHORT)) begin
                contador <= 22'd0;

                if (step < 6'd3) begin
                    step <= step + 6'd1;
                    fase <= FASE_SETUP;
                end
                else if (step == 6'd3) begin
                    step <= 6'd4; // Inicia o envio de dados na Linha 1 após os comandos de boot
                    fase <= FASE_SETUP;
                end
                else if (step >= 6'd37) begin
                    step <= MSG_IDLE;
                    fase <= FASE_IDLE;
                end
                else begin
                    // Apenas mensagens 4 e 7 terminam na linha 1.
                    if ((step == 6'd20) &&
                        ((msg_atual == 32'd4) || (msg_atual == 32'd7))) begin
                        step <= MSG_IDLE;
                        fase <= FASE_IDLE;
                    end
                    else begin
                        step <= step + 6'd1;
                        fase <= FASE_SETUP;
                    end
                end
            end
            else begin
                contador <= contador + 22'd1;
            end
        end

        FASE_IDLE: begin
            LCD_E    <= 1'b0;
            contador <= 22'd0;

            if (lcd_inicializado && panic_sync2 && !panic_exibido) begin
                msg_atual <= 32'd12;
                val_atual <= 32'd0;
                panic_exibido <= 1'b1;
                pedido_lcd <= 1'b0;
                step <= 6'd4;
                fase <= FASE_SETUP;
            end
            else if (lcd_inicializado && !panic_sync2 && reset_pendente) begin
                msg_atual <= 32'd0;
                val_atual <= 32'd0;
                reset_pendente <= 1'b0;
                pedido_lcd <= 1'b0;
                step <= 6'd4;
                fase <= FASE_SETUP;
            end
            else if (lcd_inicializado && !panic_sync2 &&
                (sinal_mes_sync2 == 3'b101) &&
                pedido_lcd) begin

                msg_atual <= num_msg_sync2;
                val_atual <= display_in_sync2;

                ultima_msg_escrita <= num_msg_sync2;
                ultimo_val_escrito <= display_in_sync2;

                pedido_lcd <= 1'b0;
                
                // Mensagens 5 e 6 começam diretamente na linha 2
                if ((num_msg_sync2 == 32'd5) || (num_msg_sync2 == 32'd6))
                    step <= 6'd21;
                else
                    step <= 6'd4;
                fase <= FASE_SETUP;
            end
        end

        default: begin
            fase <= FASE_POWERUP;
        end
    endcase
end

endmodule


// -----------------------------------------------------------------------------
// Decodificador BCD
// -----------------------------------------------------------------------------
module Decodificador_BCD(
    input [3:0] bcd,
    output reg [6:0] seg
);

always @(*) begin
    case (bcd)
        4'b0000: seg = 7'b1000000;
        4'b0001: seg = 7'b1111001;
        4'b0010: seg = 7'b0100100;
        4'b0011: seg = 7'b0110000;
        4'b0100: seg = 7'b0011001;
        4'b0101: seg = 7'b0010010;
        4'b0110: seg = 7'b0000010;
        4'b0111: seg = 7'b1111000;
        4'b1000: seg = 7'b0000000;
        4'b1001: seg = 7'b0011000;
        default: seg = 7'b1111111;
    endcase
end

endmodule