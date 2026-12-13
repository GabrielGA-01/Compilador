# Compilador C- e Sistema Operacional

Este projeto contém um compilador para a linguagem C- e um sistema operacional simplificado executado em um processador MIPS monociclo implementado em Verilog.

## Requisitos

No Linux, instale o Flex e o Bison:

```bash
sudo apt update
sudo apt install flex bison
```

Para depuração opcional, instale o GDB:

```bash
sudo apt install gdb
```

## Compilar o compilador

Entre na pasta do compilador:

```bash
cd Compilador
./compilar.sh
```

O executável criado é `Compilador/compilador`.

## Compilar um programa C-

Coloque o código-fonte em um arquivo de texto e execute:

```bash
cd Compilador
./compilador caminho/do/programa.txt
```

Por exemplo:

```bash
./compilador testes/sort.txt
```

Os resultados são gerados na pasta `output/` dentro da pasta usada durante a execução.

## Compilar o sistema operacional e os programas

Os códigos do SO e dos programas executáveis estão em `Compilador/output/Codigos_SO/`.

Para recompilar todos eles e gerar o arquivo binário combinado:

```bash
cd Compilador
./compilar_codigos_so.sh
```

O script atualiza:

- `ast.txt`
- `symbol_table.txt`
- `intermediate_code.txt`
- `assembly_code.txt`
- `quadruples_assembly_code.txt`
- `binary.txt`

Os resultados são escritos na pasta correspondente a cada código. Além disso, o script gera:

```text
Compilador/output/Codigos_SO/all_codes_binary.txt
```

Esse arquivo reúne os programas na ordem numérica e pode ser usado como entrada da memória de instruções.

## Relatório final

O relatório final do projeto está disponível no diretório raiz: [Relatório_Versão_Final.pdf](Relat%C3%B3rio_Vers%C3%A3o_Final.pdf).

## Vídeos

- [Demonstração do Sistema Operacional](https://drive.google.com/file/d/1I6aFe0PVtQnAzAW_WOulWe5SAWyxKTpI/view?usp=sharing)
- [Vídeo explicativo do Sistema Operacional e do caminho de dados](https://drive.google.com/file/d/1g8Jon1ILYdYn9W9FbhIKhuAqFDiHirTH/view?usp=sharing)

## Executar com o processador

1. Compile o sistema operacional e os programas com `compilar_codigos_so.sh`.
2. Utilize `all_codes_binary.txt` na memória de instruções definida em `Verilog/Memoria_Instrucoes.v`.
3. Recupere o projeto do Quartus extraindo a versão mais recente do arquivo `.qar` disponível na pasta `Processador-QAR`.
4. Abra o projeto recuperado no Quartus.
5. Compile e programe o arquivo de configuração no kit FPGA.
6. Use os switches e os botões da placa para selecionar e controlar a execução.

## Escrever código C-

- Declare variáveis no início da função ou do bloco; não declare variáveis dentro de `while` ou `if`.
- Use `if`, `else`, `while`, chamadas de função e vetores normalmente.
- Toda função que retorna `int` deve possuir um `return`.
- Antes de usar uma expressão aritmética complexa, atribua-a a uma variável.
- O sistema fornece as funções especiais `input()`, `output()` e `showLCD(...)` para entrada, saída e mensagens no LCD.

Exemplo:

```c
int soma(int a, int b) {
    int resultado;

    resultado = a + b;
    return resultado;
}

void main(void) {
    int a;
    int b;
    int resultado;

    a = input();
    b = input();
    resultado = soma(a, b);
    output(resultado);
}
```

## Estrutura do projeto

- `Compilador/`: compilador C-, exemplos de teste e scripts de compilação.
- `Compilador/output/Codigos_SO/`: código-fonte C-, artefatos intermediários e binários do SO e dos programas.
- `Verilog/`: módulos do processador e das novas funcionalidades do sistema operacional.
- `Relatorio/`: relatório técnico em LaTeX.
