# Engenharia de Sistemas & Arquitetura RISC-V — MC404 (IC-UNICAMP)

![Architecture](https://img.shields.io/badge/Architecture-RISC--V%20(RV32I%20%2F%20RV32IM)-2ea44f?style=flat-square)
![Languages](https://img.shields.io/badge/Languages-Assembly%20%26%20Bare--Metal%20C-0969da?style=flat-square)
![Institution](https://img.shields.io/badge/Institution-IC--UNICAMP-8250df?style=flat-square)
![Projects](https://img.shields.io/badge/Projects-13%20Labs%20%2B%201%20Trabalho%20Final-d29922?style=flat-square)

Portfólio prático de **Programação de Sistemas, Arquitetura de Computadores e Desenvolvimento Bare-Metal** construído ao longo da disciplina **MC404AB — Organização Básica de Computadores e Linguagem de Montagem** (2º Semestre de 2026) no **Instituto de Computação da UNICAMP**. O repositório reúne **+3.200 linhas de código autoral** em **Assembly RISC-V** e **C Bare-Metal sem dependências (`libc`-free)**, cobrindo desde a interface hardware-software via *syscalls* e *Memory-Mapped I/O* (MMIO) até interoperabilidade ABI C/Assembly, aritmética de ponto-fixo sem FPU, manipulação bit a bit, recursão em pilha e algoritmos numéricos e de *Machine Learning* executados diretamente sobre a ISA RV32I/RV32IM.

---

## Destaques de Engenharia

Os projetos abaixo sintetizam os maiores desafios técnicos do repositório, conectando fundamentos de baixo nível a problemas reais de computação numérica, controle embarcado e infraestrutura de sistemas.

### 1. Classificador Machine Learning *k*-NN em Assembly Puro ([`trabalho1/knn.s`](./trabalho1/knn.s)) — *599 linhas*
- **Arquitetura 100% na Pilha (*Zero Static Mutable Buffers*)**: leitura do dataset binário (`iris_q24_8.bin`), entrada de consulta e buffers intermediários alocados dinamicamente no *stack pointer* (`sp`), com apenas constantes imutáveis em `.rodata` e preservação rigorosa de contexto entre chamadas aninhadas.
- **Motor Matemático em Ponto-Fixo Q24.8 (sem FPU)**: implementação dedicada de multiplicação com produto intermediário de 64 bits via `mul`/`mulh` (`q_mul`), divisão escalada (`q_div`) e raiz quadrada pelo Método Babilônico (`q_sqrt`) para cálculo de distância Euclidiana em $n$ dimensões.
- **Otimização *Top-k* & Inferência Ponderada**: ordenação parcial estável (`sort_samples`, `find_min`, `move_min`) que interrompe a seleção após encontrar apenas os $k$ vizinhos mais próximos, seguida de votação ponderada pelo inverso da distância e cálculo de confiança percentual (incluindo detecção de *exact match* quando $d = 0$).

### 2. Driver MMIO & Controle de Veículo Autônomo ([`lab12/main.s`](./lab12/main.s))
- **Comunicação Direta com Hardware via MMIO**: interface direta com registradores mapeados em memória a partir do endereço base `0xFFFF0100` (GPS com sincronização por *busy-waiting*, direção/volante, motor de tração e freio de mão).
- **Malha Fechada de Navegação**: leitura contínua de telemetria `(X, Z)` e ângulo de Euler `Y` para execução de curva inicial controlada, estabilização de trajetória por corredor (`Z_MIN`–`Z_MAX`) e parada automática precisa na coordenada alvo.

### 3. Biblioteca Híbrida C/Assembly Compatível com ABI RISC-V ([`lab10/main.s`](./lab10/main.s)) — *317 linhas*
- **Contrato Binário (ABI RV32IM)**: exportação de rotinas (`.globl`) para *linking* transparente com programas em C, respeitando integralmente convenções de passagem de parâmetros (`a0`–`a7`) e preservação de registradores.
- **Três Módulos Integrados**:
  - *Runtime I/O & Conversão*: reimplementação bare-metal de `puts`, `gets`, `atoi`, `itoa` (multi-base) e `exit` sobre *syscalls* Linux/RISC-V.
  - *Decodificação de Árvore de Huffman*: travessia binária de `struct Node` alocadas em C por meio de aritmética direta de ponteiros em memória.
  - *Primitivas para K-Means*: cálculo de distância Euclidiana (`distancia`), busca de índice mínimo (`min`) e cálculo de centróides por média inteira (`means`).

### 4. Simulação 2D de Dinâmica de Fluidos (CFD) com *Bit-Packing* ([`lab9/main.s`](./lab9/main.s)) — *351 linhas*
- **Compactação em Palavra de 32 Bits**: codificação e extração de pressão local e componentes vetoriais com sinal (`vx`, `vy` de 10 bits) em uma única *word* por célula usando deslocamentos aritméticos (`slli`/`srai`) e saturação (*clamping*) em `[-512, 511]`.
- ***Double Buffering* com *Pointer Swap* em $O(1)$**: alternância direta entre ponteiros de grade principal e auxiliar a cada passo temporal, eliminando cópias de matriz entre iterações.

### 5. *Floodfill* Recursivo & Renderização em Canvas ([`lab11/main.s`](./lab11/main.s)) — *237 linhas*
- **Manipulação Manual de *Call Stack***: alocação e restauração explícita de frames de 16 bytes (`ra`, `a0`, `a1`, `a2`) para recursão em 4 direções sobre grade 64×64 sem corrupção de contexto.
- **I/O de Arquivos & Gráficos via *Syscall***: abertura, leitura e fechamento de imagem binária (`mapa.pgm`) via *syscalls* (`open` 1024, `read` 63, `close` 57) e renderização pixel a pixel via *syscalls* gráficas (`setCanvasSize` 2201 / `setPixel` 2200).

---

## Competências Técnicas Mapeadas para o Mercado

| Área de Atuação | Competências Demonstradas no Repositório |
| :--- | :--- |
| **Sistemas Embarcados, Firmware & IoT** | Acesso a periféricos via **MMIO** (`lb`/`sb`/`lw`/`sw`), sincronização por *polling*/*busy-waiting*, controle em malha fechada e execução **bare-metal** sem `libc` ou sistema operacional completo. |
| **Engenharia de Sistemas & Infraestrutura** | Invocação direta de *syscalls* Linux/RISC-V (`ecall`: `read`, `write`, `open`, `close`, `exit`), *inline assembly* (`__asm__ __volatile__`), *memory layout* (`.text`, `.rodata`, `.data`, `.bss`) e controle manual de buffers. |
| **Compiladores, Runtime & Arquitetura** | Aderência estrita à **ABI RISC-V** (`a0`–`a7`, `s0`–`s11`, `sp`, `ra`), gerenciamento manual de *stack frames*, *endianness* (Big/Little Endian), pipeline `.c → .s → .o → .x` e *cross-compilation*. |
| **Edge AI & Computação Numérica** | Aritmética em **ponto-fixo Q24.8** sem FPU, emulação de multiplicação/divisão binária em hardware restrito, decodificação IEEE 754 (32 bits), inferência *k*-NN, primitivas de *K-Means* e simulações numéricas 1D/2D. |

---

## Mapa Completo do Repositório

| Módulo | Título | Linguagem / ISA | Principais Conceitos Aplicados |
| :--- | :--- | :--- | :--- |
| [`lab0`](./lab0) | Pipeline de Compilação e Montagem | C / Assembly / Makefile | Etapas `.c → .s → .o → .x` com `clang-15`, `as` e `ld`; compilação e ligação multi-módulo. |
| [`lab1`](./lab1) | Calculadora Bare-Metal | C Bare-Metal + Inline Asm | Ponto de entrada `_start`, *inline assembly* para *syscalls* `read` (63), `write` (64) e `exit` (93) sem `libc`. |
| [`lab2`](./lab2) | Depuração em Baixo Nível | Assembly RV32I | Depuração interativa estilo GDB no simulador ALE, inspeção de registradores/memória e manipulação bit a bit. |
| [`lab3`](./lab3) | Decodificador IEEE 754 & Endianness | C Bare-Metal | Extração de sinal, expoente e mantissa (32 bits), complemento de 2 e formatação Big/Little Endian em binário/hexa. |
| [`lab4`](./lab4) | Emulação de ALU (sem Extensão M) | C Bare-Metal | Multiplicação *shift-and-add* e divisão restauradora com resto usando exclusivamente deslocamentos e máscaras. |
| [`lab5`](./lab5) | MDC e MMC Iterativos | Assembly RV32IM | Algoritmo de Euclides em Assembly puro, conversão ASCII ↔ inteiro e I/O direto via *syscalls*. |
| [`lab6`](./lab6) | Difusão Numérica de Fluidos 1D | Assembly RV32IM | Discretização por estêncil em memória, aritmética com sinal (`srai`) e atualização com buffer auxiliar. |
| [`lab7`](./lab7) | Trilateração de GPS 2D | Assembly RV32IM | Parsing de inteiros com sinal, cinemática de 3 satélites e raiz quadrada inteira pelo Método Babilônico. |
| [`lab8`](./lab8) | Ordenação em Ponto-Fixo Q24.8 | Assembly RV32IM | Parsing fracionário, conversão Q24.8 com arredondamento e ordenação em memória via *Insertion Sort*. |
| [`lab9`](./lab9) | Dinâmica de Fluidos 2D (CFD) | Assembly RV32IM | Empacotamento 32-bit (`pressão`, `vx`, `vy`), gradientes de pressão/viscosidade, *clamping* e *pointer swap*. |
| [`lab10`](./lab10) | Biblioteca ABI C/Assembly | Assembly RV32IM | Rotinas `puts`, `gets`, `atoi`, `itoa`, `exit`, decodificador de Árvore de Huffman e primitivas de *K-Means*. |
| [`lab11`](./lab11) | *Floodfill* Recursivo em PGM | Assembly RV32IM | Leitura de `.pgm` via *syscalls*, recursão em pilha com preservação de `ra`/args e renderização em Canvas 64×64. |
| [`lab12`](./lab12) | Veículo Autônomo via MMIO | Assembly RV32IM | Driver de periféricos em `0xFFFF0100`, sincronização por *busy-waiting* e controle direcional por GPS. |
| [`trabalho1`](./trabalho1) | Classificador *k*-NN em Q24.8 | Assembly RV32IM | Alocação 100% em pilha, distância Euclidiana $n$-D, seleção parcial *Top-k* e votação ponderada por distância. |

---

## Stack Tecnológica & Como Executar

- **Compilação & Montagem**: `clang-15` (*cross-compiler* para alvo `riscv32`), GNU RISC-V Binutils (`riscv64-unknown-elf-as`, `riscv64-unknown-elf-ld`) e `Make`.
- **Execução & Depuração**: [Simulador RISC-V ALE](https://riscv-ale.ic.unicamp.br/) (ambiente adotado na disciplina para execução ELF RV32IM, depuração interativa, Canvas gráfico e periféricos MMIO do MC404 Town).

### Compilando Projetos em C + Makefile (`lab0`, `lab1`)
```bash
cd lab1 && make
# Flags utilizadas: clang-15 --target=riscv32 -march=rv32g -mabi=ilp32d -mno-relax -fno-addrsig
# Ligação ELF32: riscv64-unknown-elf-ld -m elf32lriscv
```

### Montando e Ligando Programas em Assembly (`lab5`–`lab12`, `trabalho1`)
```bash
riscv64-unknown-elf-as -march=rv32im -mabi=ilp32 trabalho1/knn.s -o knn.o
riscv64-unknown-elf-ld -m elf32lriscv knn.o -o knn.x
```
Em seguida, carregue o executável `.x` gerado (e arquivos de entrada como [`lab11/mapa.pgm`](./lab11/mapa.pgm) ou `iris_q24_8.bin`, quando aplicável) no simulador **RISC-V ALE** para execução ou depuração passo a passo.

---

## Contexto Acadêmico & Autor

- **Disciplina**: [MC404AB — Organização Básica de Computadores e Linguagem de Montagem (2S2026)](https://ic.unicamp.br/~allanms/mc404-S22026/MC404AB/) — Prof. Allan M. de Souza, Instituto de Computação (IC-UNICAMP).
- **Autor**: João Gabriel Iuzviak Mantagute — [GitHub @mantagute](https://github.com/mantagute).
