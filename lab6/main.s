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

write_input_procedure:

    la t0, output_buffer # ponteiro para buffer de output
    mv t1, s3 # tamanho do main buffer
    mv t2, s1 # ponteiro para main buffer 

    li t3, 0 # index

    format_output_loop:

        beq t3, t1, end_format_output_loop

        lbu t4, 0(t2) # carrega byte atual do main buffer

        li t5, 10

        bge t4, t5, greater_than_10

        li t5, 48
        
        sb t5, 0(t0) # preenche o byte do digito das dezenas com "0"

        addi t4, t4, 48 # converte de int para char

        sb t4, 1(t0) # preenche o byte do digito das unidades com o valor do main buffer

        j continue

        greater_than_10:

        li t6, 10

        div t5, t4, t6 # calcula digito das dezenas 

        rem t4, t4, t6 # calcula digito das unidades

        addi t5, t5, 48 # int to char
        addi t4, t4, 48

        sb t5, 0(t0)
        sb t4, 1(t0)

        continue: 

        li t5, 32 # carrega o char " ".

        sb t5, 2(t0) # preenche o byte com espaco.

        addi t2, t2, 1
        addi t0, t0, 3 # output do buffer posui numero ocupando 2 bytes e um espaco.
        addi t3, t3, 1

        j format_output_loop

    end_format_output_loop:

    li a0, 1            # file descriptor = 1 (stdout)
    la a1, output_buffer       # buffer

    li t6, 3
    mul a2, t1, t6 # tamanho do buffer de output

    li a7, 64           # syscall write (64)
    ecall
    ret

diffusion_1d:
    # a0  buffer
    # a1  n
    # a2  passos

    beqz a2, diffusion_1d_end

    la a3, aux_buffer # ponteiro para buffer auxiliar

    execute_simultaion:

        beqz a2, diffusion_1d_end

        lbu s5, 0(a0) # carregando primeiro byte do main buffer e alocando,simetricamente, no aux buffer. cte
        sb s5, 0(a3)


        addi s6, a1, -1
        add t2, a0, s6 # aponta para ultima posicao do main buffer
        add t3, a3, s6 # aponta para ultima posicao do aux buffer

        lbu s5, 0(t2) # carregando ultimo byte do main buffer e alocando, simetricamente, no aux buffer. cte
        sb s5, 0(t3)

        li t4, 1 # index

        while:
            
            beq t4, s6, end_while # finaliza se percorremos todo o main buffer


            mv t6, a0 # copia do main buffer - para trabalho
            mv t3, a3 # copia do aux buffer - para trabalho

            add t6, t6, t4 # salto para o index atual 
            add t3, t3, t4


            lbu t0, 0(t6) # v[i] - center
            lbu t1, -1(t6) # v[i-1] - left
            lbu t5, 1(t6) # v[i+1] - right


            add t1, t1, t5 # soma do anterior com o futuro.

            li s8, -2

            mul t5, t0, s8 # atual com contribuicao maior e negativa

            add t1, t1, t5 # difference

            srai t1, t1, 2 # change

            add t0, t0, t1 # new value 

            sb t0, 0(t3) # carrega no index atual do buffer de trabalho

            addi t4, t4, 1 # index++
        
            j while

        end_while:
        
        li t4, 1 # start no primeiro byte nao constante

        copy_loop:

            beq t4, s6, end_copy_loop

            mv t3, a3 # origem
            add t3, t3, t4

            mv t6, a0 # destino 
            add t6, t6, t4

            lbu t0, 0(t3)
            sb t0, 0(t6) 

            addi t4, t4, 1

            j copy_loop

        end_copy_loop:

        addi a2, a2, -1 # diminui passos a serem dados

        j execute_simulation

diffusion_1d_end:
    ret

_start:

    # read from Linux stdin
    
    jal read_input_procedure

    la t0, input_buffer # carrega o endereco do buffer de input.

    lbu t1, 0(t0) # carregando byte 0 do buffer.
    lbu t2, 1(t0)

    li t3, 10 # carrega multiplicador 10 no registrador t3.

    addi t1, t1, -48 # convertendo de char para int. 

    addi t2, t2, -48

    mul t1, t1, t3

    add s0, t1, t2 # definicao do numero de passos armazenado em s0.

    addi t0, t0, 3 # avanca o endereco do buffer de input em 3 bytes, para pular o numero de passos e o \n.

    la s1, main_buffer # ponteiro para o endereco do buffer de trabalho

    mv t4, s1 # ponteiro de escrita no buffer de trabalho

    addi s2, a0, -1 # definicao do tamanho de bytes do array de input, sem considerar o \n. Mas ele considera os espacos.

    li t5, 3 # contador inicializado em 3, acompanhamento do byte de iteracao do buffer de input a partir do primeiro byte do array de numeros.

    li s3, 0 # contador inicializado em 0, define quantidade de bytes no main buffer.

    char_to_number_array_loop:

        bge t5, s2, end_char_to_number_array_loop
    
        char_to_number_array: 

            lbu t1, 0(t0) # carregando byte referente as dezenas do numero.
            lbu t2, 1(t0) # carregando byte referente as unidades do numero.

            li t6, 10 # carrega multiplicador 10 no registrador t2.

            addi t1, t1, -48 # convertendo de char para int. 
            addi t2, t2, -48

            mul t1, t1, t6

            add t6, t1, t2 # definicao do numero 

            sb t6, 0(t4) # preenche byte atual do main buffer com o numero encontrado

            addi t0, t0, 3

            addi t5, t5, 3

        end_char_to_number_array:

        addi t4, t4, 1
        addi s3, s3 , 1

        j char_to_number_array_loop

    end_char_to_number_array_loop:

    # Return: array, n, iterations --- s1, s3, s0

    mv a0, s1 # buffer de trabalho
    mv a1, s3 # tamanho do buffer
    mv a2, s0 # passos 

    # execute a diffusion_1d
    # Uses: array, n, iterations
    jal diffusion_1d

    # write on Linux stdout
    # Uses: array, n --- s1, s3 
    jal write_input_procedure

    # syscall exit
    li a0, 0
    li a7, 93
    ecall