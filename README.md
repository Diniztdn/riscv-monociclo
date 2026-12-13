# RISC-V Monociclo

Processador RISC-V (RV32I) monociclo feito em Verilog como projeto acadêmico.

Suporta todas as 40 instruções da base RV32I, incluindo `ecall`, `ebreak`, acessos de 8/16/32 bits à memória e detecção de instrução ilegal ou falha de memória.

## Como executar os programas

1. **Pelo testbench do projeto (`programa.txt`):**
   ```bash
   iverilog -g2012 -o processador_tb.out src/*.v testbench/processador_tb.v
   vvp processador_tb.out
   ```
   O programa padrão é carregado de `programa.txt` (em hexadecimal, uma instrução de 32 bits por linha).

2. **Executando os programas de `programas/` (ex.: `quicksort.hex`):**
   - Copie o arquivo `.hex` desejado (como `programas/quicksort.hex`, gerado a partir de `assembly/quicksort.s`) para `programa.txt` e rode o comando acima, ou execute com o testbench de topo em `testbenches/top/tb_riscv.v` passando `+PROG=programas/quicksort.hex`.

## Testbenches com o Makefile do projeto

Para compilar e verificar todos os testbenches unitários e de integração usando o `Makefile.projeto`:

```bash
make -f Makefile.projeto unit
make -f Makefile.projeto integration
```

Para rodar apenas um módulo específico (ex.: `ula`):

```bash
make -f Makefile.projeto unit M=ula
```
