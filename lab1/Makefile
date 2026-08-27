AS = riscv64-unknown-elf-as
LD = riscv64-unknown-elf-ld

# Flags de compilação e ligação
CFLAGS = --target=riscv32 -march=rv32g -mabi=ilp32d -mno-relax -fno-addrsig
LDFLAGS = -m elf32lriscv

# Regra principal (gera o executável final)
all: calculator.x

# 1. C (.c) -> Assembly (.s)
start.s: start.c
	clang-15 $(CFLAGS) -S start.c -o start.s

calculator.s: calculator.c
	clang-15 $(CFLAGS) -S calculator.c -o calculator.s

# 2. Assembly (.s) -> Objeto (.o)
start.o: start.s
	$(AS) start.s -o start.o

calculator.o: calculator.s
	$(AS) calculator.s -o calculator.o

# 3. Liga todos os arquivos objeto no executável calculator.x
calculator.x: start.o calculator.o
	$(LD) $(LDFLAGS) start.o calculator.o -o calculator.x

# Limpeza dos arquivos intermediários e executável
clean:
	rm -f start.s calculator.s start.o calculator.o calculator.x

.PHONY: all clean