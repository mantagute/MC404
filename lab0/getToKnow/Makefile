# Montador GNU
AS = riscv64-unknown-elf-as

# Flags requeridas pelo exercício para Clang + RISC-V 32
CFLAGS = --target=riscv32 -march=rv32g -mabi=ilp32d -mno-relax -fno-addrsig

all: prog.o

# 1. Compilação usando clang-15 (C -> Assembly .s)
prog.s: prog.c
	clang-15 $(CFLAGS) prog.c -S -o prog.s

# 2. Montagem (Assembly .s -> Objeto .o)
prog.o: prog.s
	$(AS) prog.s -o prog.o

clean:
	rm -f prog.s prog.o