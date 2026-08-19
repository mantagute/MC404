AS = riscv64-unknown-elf-as
LD = riscv64-unknown-elf-ld

# Flags de compilação e ligação
CFLAGS = --target=riscv32 -march=rv32g -mabi=ilp32d -mno-relax -fno-addrsig
LDFLAGS = -m elf32lriscv


# Regra principal (gera o executável final)
all: prog.x

# 1. C(.c) -> Assembly (.s)
arquivo1.s: arquivo1.c
	clang-15 $(CFLAGS) -S arquivo1.c -o arquivo1.s

arquivo2.s: arquivo2.c
	clang-15 $(CFLAGS) -S arquivo2.c -o arquivo2.s

# 2. Assembly (.s) -> Objeto (.o)
arquivo1.o: arquivo1.s
	$(AS) arquivo1.s -o arquivo1.o

arquivo2.o: arquivo2.s
	$(AS) arquivo2.s -o arquivo2.o

# 3. Liga todos os arquivos objeto no executável prog.x
prog.x: arquivo1.o arquivo2.o
	$(LD) $(LDFLAGS) arquivo2.o arquivo1.o -o prog.x