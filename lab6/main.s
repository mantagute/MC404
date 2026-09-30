# ============================================================
# 1D Fluid Diffusion - RV32I
#
# Formula:
#   difference = left + right - 2 * center
#   change     = difference >> 2
#   new_value  = center + change
#
# The first and last elements remain unchanged.
# All test cases have a number of elements >= 3.

# ============================================================
# Constants Definition

.equ MAX_SHAPE, 128
.equ MAX_INPUT, MAX_SHAPE * 3

# ============================================================
# Data Segment

.data

main_buffer:   .space MAX_SHAPE * 4
aux_buffer:    .space MAX_SHAPE * 4
input_buffer:  .space MAX_INPUT
output_buffer: .space MAX_INPUT

# ============================================================
# Code Segment

.text

.globl _start

read_input_procedure:
    li a0, 0            # file descriptor = 0 (stdin)
    la a1, input_buffer # buffer
    li a2, MAX_INPUT    # size - Reads input
    li a7, 63           # syscall read (63)
    ecall
    ret

_start:

    # read from Linux stdin
    
    jal read_input_procedure

    la t0, input_buffer # carrega o endereco do buffer de input.

    lbu t1, 0(t0) # carregando byte 0 do buffer.
    lbu t2, 1(t0)

    li t3, 10 # carrega multiplicador 10 no registrador t3.

    addi s0, t1, -48 # convertendo de char para int. 

    addi s1, t2, -48

    mul s0, s0, t3

    add s2, s0, s1 # definicao do numero de passos armazenado em s2.

    jal read_input_procedure

    la s0, input_buffer # carrega o endereco do buffer de input.

    la s1, main_buffer # ponteiro para o endereco do buffer de trabalho

    mv t5, s1 # buffer de trabalho

    addi s3, a0, -1 # definicao do tamanho de bytes do array de input, sem considerar o \n. Mas ele considera os espacos.

    li t6, 0 # contador inicializado em 0, acompanhamento do byte de iteracao do buffer de input.

    li s4, 0 # contador inicializado em 0, define quantidade de bytes no main buffer.

    char_to_number_array_loop:

    beq s3, t6 end_char_to_number_array_loop
    
        char_to_number_array: 
        
            beq s0, 32, end_char_to_number_array # verifica se encontramos o " " e, entao, finaliza conversao.

            lbu t0, 0(s0) # carregando byte referente as dezenas do numero.
            lbu t1, 1(s0) # carregando byte referente as unidades do numero.

            li t2, 10 # carrega multiplicador 10 no registrador t2.

            addi t0, t0, -48 # convertendo de char para int. 
            addi t1, t1, -48

            mul t3, t0, t2

            add t4, t3, t1 # definicao do numero 

            sb t4, 0(t5) # preenche byte atual do main buffer com o numero encontrado

            addi s0, s0, 3

            addi t5, t5, 1

        end_char_to_number_array:

        addi t6, t6, 1
        addi s4, s4, 1

    end_char_to_number_array_loop:

    # Return: array, n, iterations

    # execute a diffusion_1d
    # Uses: array, n, iterations
    jal diffusion_1d

    # write on Linux stdout
    # Uses: array, n
    jal write_input_procedure

    # syscall exit
    li a0, 0
    li a7, 93
    ecall