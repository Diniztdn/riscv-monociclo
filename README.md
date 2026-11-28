# RISC-V Monociclo

Processador RISC-V monociclo feito em Verilog como projeto acadêmico, seguindo o livro *Digital Design and Computer Architecture* do Harris & Harris.

Executa 14 instruções: `lw`, `sw`, `add`, `sub`, `and`, `or`, `slt`, `addi`, `andi`, `ori`, `slti`, `beq`, `bne` e `jal`.

## Simulando com Icarus Verilog

```bash
iverilog -o processador_tb.out src/processador.v src/nucleo.v src/controller.v src/maindec.v src/uladec.v src/datapath.v src/pc.v src/adder.v src/mux.v src/extend.v src/registerfile.v src/ula.v src/memoria_instrucoes.v src/memoria_dados.v testbench/processador_tb.v
vvp processador_tb.out
```

O programa executado é carregado de `programa.txt` (palavras de 32 bits em hexadecimal, uma por linha).
