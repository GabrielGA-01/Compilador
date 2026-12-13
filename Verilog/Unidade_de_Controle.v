module Unidade_de_Controle(
input [5:0] Opcode,
output reg HLT,
output reg RegULA,
output reg SinalMemoria,
output reg [2:0] SinalMES,
output reg [2:0] SinalBanco,
output reg [1:0] SinalMuxE,
output reg [1:0] SinalMuxEE,
output reg [2:0] SinalMuxPC,
output reg [2:0] SinalGEN,
output reg [4:0] SinalULA,
output reg SinalMADMP,
output reg [1:0] SinalMI
);

always @(*)
begin
    SinalMES = 3'b000;
    SinalMADMP = 1'b0; // Padrão: 0 para todas as instruções
    SinalMI = 2'b00;   // Padrão: 00 para o SinalMI
            
    case(Opcode)
// Formato 7 - hlt
        6'b000000:
        begin
            HLT = 1'b1;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b110;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 7 - nop
        6'b000001:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b110;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 7 - jmp
        6'b000010:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b001;
            SinalGEN = 3'b110;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 7 - jal
        6'b000011:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b010;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b001;
            SinalGEN = 3'b110;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - add
        6'b000100:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - sub
        6'b000101:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b00001; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - mul
        6'b000110:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b01100; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - div
        6'b000111:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b01101; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - and
        6'b001000:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b00010; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - or
        6'b001001:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b00011; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 1 - xnor
        6'b001010:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b000;
            SinalULA = 5'b00101; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - addi
        6'b001011:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - subi
        6'b001100:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00001; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - muli
        6'b001101:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b01100; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - divi
        6'b001110:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b01101; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - andi
        6'b001111:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00010; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - ori
        6'b010000:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00011; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - not
        6'b010001:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00100; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - sl
        6'b010010:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - sr
        6'b010011:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - mov
        6'b010100:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b01110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - loadd
        6'b010101:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b10;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 2 - loadr
        6'b010110:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b10;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b001;
            SinalULA = 5'b01110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - beq
        6'b010111:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b01000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - bnq
        6'b011000:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b01001; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - blt
        6'b011001:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b01010; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - bgt
        6'b011010:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b01011; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - stored
        6'b011011:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b1;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b010;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - storer
        6'b011100:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b1;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b010;
            SinalULA = 5'b01110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 4 - movi
        6'b011101:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b011;
            SinalULA = 5'b01111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 4 - loadi
        6'b011110:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b001;
            SinalMuxE = 2'b10;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b011;
            SinalULA = 5'b01111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 4 - in
        6'b011111:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b001; // IN = 3'b001
            SinalBanco = 3'b001;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b011;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 4 - pop
        6'b100000:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b011;
            SinalMuxE = 2'b10;
            SinalMuxEE = 2'b10;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b011;
            SinalULA = 5'b01110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 5 - out
        6'b100001:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b010; // OUT = 3'b010
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b100;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 5 - jr
        6'b100010:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b011;
            SinalGEN = 3'b100;
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 6 - storei
        6'b100011:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b1;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b101;
            SinalULA = 5'b01111; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 6 - push
        6'b100100:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b1;
            SinalMES = 3'b000;
            SinalBanco = 3'b010;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b01;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b101;
            SinalULA = 5'b01110; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - ble
        6'b100101:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b10001; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 3 - bge
        6'b100110:
        begin
            HLT = 1'b0;
            RegULA = 1'b1;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b010;
            SinalGEN = 3'b010;
            SinalULA = 5'b10010; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 5 - bufBR
        6'b100111:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b100;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b100;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
        // Formato 5 - bufPC
        6'b101000:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b100;
            SinalGEN = 3'b100;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
        end
         // Formato 7 - aplBuf
        6'b101001:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b101;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b101;
            SinalGEN = 3'b110;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b10; // SinalMI configurado com valor 10 para aplBuf
        end
          // Formato 7 - LB
          6'b101100:
          begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b011;
            SinalBanco = 3'b110;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b110;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
          end
          // Formato 7 - LBL
          6'b101101:
          begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b100;
            SinalBanco = 3'b110;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b110;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
          end
          // Formato 3 - disp
          6'b101111:
          begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b101;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b010;
            SinalULA = 5'b00000; 
            SinalMADMP = 1'b0;
            SinalMI = 2'b00;
          end    
          // Formato 7 - updMADMP
          6'b110000:
          begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b00;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b110;
            SinalULA = 5'b00000;
            SinalMADMP = 1'b1;
            SinalMI = 2'b00;
          end    
          // Formato 5 - quant
          6'b101010:
          begin
            HLT = 1'b0;
            RegULA = 1'b0;
            SinalMemoria = 1'b0;
            SinalMES = 3'b000;
            SinalBanco = 3'b000;
            SinalMuxE = 2'b01;
            SinalMuxEE = 2'b00;
            SinalMuxPC = 3'b000;
            SinalGEN = 3'b100;
            SinalULA = 5'b01110; // Soma zero no registrador lido EA
            SinalMADMP = 1'b0;
            SinalMI = 2'b01;
          end    			 
			 
        // Default - HLT
        default:
        begin
            HLT = 1'b0;
            RegULA = 1'b0;     // Registrador para ULA
            SinalMemoria = 1'b0; // Controla escrita na memória principal
            SinalMES = 3'b101;   // [011] = LB, [010] = OUT, [001] = IN, [000] = default
            SinalBanco = 3'b000;   // [000] = sem escrita, [001] = escrita padrao, [010] = escrita especial, [011] = ambos, [100] = buffer
            SinalMuxE = 2'b00;   // [00] = Switches, [01] = ULA, [10] = Memoria
            SinalMuxEE = 2'b00; // [00] = RAL, [01] = Push, [10] = Pop
            SinalMuxPC = 3'b000;   // [000] = PC, [001] = J, [010] = Desvio, [011] = JR, [100] = buffer<=JR
            SinalGEN = 3'b110;   // Num Formato - 1
            SinalULA = 5'b11111; 
            SinalMADMP = 1'b0;	// Atualiza a posição de acesso da MADMP
            SinalMI = 2'b00;		// [00] = Nada, [01] = Atualiza o quantum, [10] = Define o retorno ao SO
        end
    endcase
    
end

endmodule 