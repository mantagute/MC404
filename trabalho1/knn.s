.section .rodata 
    output_template: .ascii "class 000 with 000.000% confidence\n"
    dataset_file: .asciz "iris_q24_8.bin"

.text

.globl _start

_start:

    mv s11, sp

    li t0, 65536

    sub sp, sp, t0

    mv s3, sp # buffer de input

    mv a0, s3
    mv a1, t0
    jal ra, load_dataset

    lw s4, 0(s3) # numero de features

    slli t0, s4, 2 
    addi t0, t0, 1 # bytes por amostra

    addi t1, a0, -4
    div s5, t1, t0 # amostras

    addi sp, sp, -1024

    mv a0, sp
    li a1, 1024

    jal ra, read

    mv a0, sp

    jal ra, get_k

    mv s0, a0 # k
    mv s1, a1 # worker_buffer

    slli t0, s4, 4

    sub sp, sp, t0

    mv s6, sp # buffer de amostra 

    mv s7, s6 # worker 
    li s8, 0 # worker counter 

    input_loop:

        bge s8, s4, end_input_loop
        mv a0, s1
        jal ra, get_data

        sw a0, 0(s7)
        mv s1, a1
        addi s7, s7, 4 
        addi s8, s8, 1
        j input_loop

    end_input_loop:

    slli t0, s5, 4 

    sub sp, sp, t0

    mv s7, sp # buffer de distancias 

    addi s8, s3, 4 # flor 0

    slli s9, s4, 2 # bytes por amostra

    addi s9, s9, 1

    mv s1, s7 # worker buffer

    li s2, 0 # contador de flores

    samples_loop:

        bge s2, s5, end_samples_loop

        mv a0, s8
        mv a1, s6
        mv a2, s4
        jal ra, calculate_distance

        sw a0, 0(s1)
        add s8, s8, s9

        lbu t0, -1(s8) # classe 
        sw t0, 4(s1)

        addi s1, s1, 8
        addi s2, s2, 1
        j samples_loop
    
    end_samples_loop:       
        mv a0, s7
        mv a1, s5
        mv a2, s0
        jal ra, sort_samples

    lw t0, 0(s7)

    beqz t0, match

    addi sp, sp, -1024
    mv s8, sp

    li t6, 256
    li t5, 0
    mv t4, s8

    zero_loop:

        bge t5, t6, end_zero
        sw zero, 0(t4)

        addi t4, t4, 4
        addi t5, t5, 1
        j zero_loop
    
    end_zero:
        li s9, 0 # peso total
        mv s1, s7 # candidatos
        li s2, 0 # counter

        weights_loop:
            bge s2, s0, end_weights
            li a0, 256
            lw a1, 0(s1)

            jal ra, q_div

            add s9, s9, a0
            
            lw t0, 4(s1)
            slli t0, t0, 2
            add t0, s8, t0
            lw t1, 0(t0)
            add t1, t1, a0
            sw t1, 0(t0)

            addi s1, s1, 8
            addi s2, s2, 1
            j weights_loop

        end_weights:
            li s1, 0 # best
            li s2, -1000 # biggest weight
            li t0, 0 # current class 
            li t1, 256 # max to iterate 
            mv t2, s8 

        winner_loop:
            bge t0, t1, end_winner

            lw t3, 0(t2)
            ble t3, s2, next_class
            mv s2, t3
            mv s1, t0 

            next_class:
                addi t2, t2, 4
                addi t0, t0, 1
                j winner_loop

        end_winner:
            li t0, 100
            mul a0, s2, t0
            mv a1, s9
            jal ra, q_div

            mv a1, a0
            mv a0, s1
            jal ra, print_result
            j finish
            
            


    match:
        lw a0, 4(s7)
        li a1, 25600
        jal ra, print_result
    
    finish:

    mv sp, s11
    
    li a0, 0
    li a7, 93
    ecall

read:
    mv a2, a1          # size
    mv a1, a0          # buffer
    li a0, 0           # stdin
    li a7, 63          # syscall read (63)
    ecall
    ret

load_dataset:
    mv t0, a0 # buffer
    mv t1, a1 # size

    la a0, dataset_file 
    li a1, 0 # stdin
    li a7, 1024 # syscall open
    ecall

    mv t2, a0
    mv a1, t0
    mv a2, t1
    li a7, 63 # syscall read
    ecall

    mv t3, a0 # total bytes

    mv a0, t2
    li a7, 57 # syscall close
    ecall

    mv a0, t3 

    ret

get_k:

    lbu t0, 0(a0)
    lbu t1, 1(a0)

    # char to int 
    addi t0, t0, -48
    addi t1, t1, -48 

    addi a0, a0, 2

    mv a1, a0

    li t2, 10 
    mul t0, t0, t2
    add t0, t0, t1 # k

    mv a0, t0
    ret 

get_data:

    li t0, 32
    li t5, 45 # '-'
    li t6, 0 # signal flag

    get_data_loop:

        lbu t1, 0(a0)

        beq t1, t0, deal_with_space

        beq t1, t5, deal_with_negative

        j get_digits

        deal_with_space:
            addi a0, a0, 1
            j get_data_loop

        deal_with_negative:
            li t6, 1 # negative on
            addi a0, a0, 1
            j get_data_loop

        get_digits:
        
            lbu t1, 0(a0)
            lbu t2, 1(a0)
            lbu t3, 2(a0)

            addi t1, t1, -48
            addi t2, t2, -48
            addi t3, t3, -48

            li t0, 100
            li t5, 10

            mul t1, t1, t0
            mul t2, t2, t5
            add t1, t1, t2
            add t1, t1, t3

            lbu t2, 4(a0)
            lbu t3, 5(a0)
            lbu t4, 6(a0)

            addi t2, t2, -48
            addi t3, t3, -48
            addi t4, t4, -48

            mul t2, t2, t0
            mul t3, t3, t5
            add t2, t2, t3
            add t2, t2, t4

            addi a1, a0, 7

            slli t1, t1, 8 # int

            slli t2, t2, 8
            li t0, 1000
            div t2, t2, t0

            add t1, t1, t2 

            beq t6, zero, its_over

            xori t1, t1, -1
            addi t1, t1, 1

    its_over:
        mv a0, t1
        ret

get_word:   
    lbu t0, 0(a0)
    lbu t1, 1(a0)
    lbu t2, 2(a0)
    lbu t3, 3(a0)

    slli t1, t1, 8
    slli t2, t2, 16
    slli t3, t3, 24

    or t0, t0, t1
    or t0, t0, t2 
    or a0, t0, t3 

    ret

print_result:
    addi sp, sp, -64

    sw s2, 48(sp) 
    sw s1, 52(sp)
    sw s0, 56(sp)
    sw ra, 60(sp)

    mv s0, a0 # classe
    mv s1, a1 # confianca 
    mv s2, sp # buffer 

    la t0, output_template
    mv t1, s2
    li t2, 0 # counter
    li t3, 35 # max

    loop_copy:

    bge t2, t3, end_copy

        lbu t4, 0(t0)
        sb t4, 0(t1)
        addi t0, t0, 1
        addi t1, t1, 1
        addi t2, t2, 1
    
        j loop_copy
    
    end_copy:

        mv a0, s0
        addi a1, s2, 6
        jal ra, format_output

        srli a0, s1, 8
        addi a1, s2, 15
        jal ra, format_output

        andi t0, s1, 255
        li t6, 1000
        mul t0, t0, t6
        srli a0, t0, 8
        addi a1, s2, 19

        jal ra, format_output

        li a0, 1 # stdout
        mv a1, s2 # buffer na pilha
        li a2, 35 # size
        li a7, 64 
        ecall

        lw s2, 48(sp)
        lw s1, 52(sp)
        lw s0, 56(sp)
        lw ra, 60(sp)
        addi sp, sp, 64
        ret

format_output:
    li t0, 10
    li t1, 100

    div t2, a0, t1 # centena
    rem t3, a0, t1

    div t4, t3, t0 # dezena
    rem t3, a0, t0 # unidade

    addi t2, t2, 48
    addi t4, t4, 48
    addi t3, t3, 48

    sb t2, 0(a1)
    sb t4, 1(a1)
    sb t3, 2(a1)

    ret 

q_mul: 
    mul t0, a0, a1
    mulh t1, a0, a1
    srli t0, t0, 8
    slli t1, t1, 24 
    or a0, t0, t1 
    ret

q_div:
    slli t0, a0, 8
    div a0, t0, a1
    ret

q_sqrt: # adaptado do lab 7

    blez a0, sqrt_end

    slli a0, a0, 8

    li t2, 21                   # t2 = Contador de iterações (precisão)
    mv t0, a0                   # Copia o valor de entrada para t0
    srli t0, t0, 1              # t0 = Chute inicial (Entrada / 2)

    loop_sqrt:
        divu t1, a0, t0              # t1 = Entrada / Chute
        add t1, t1, t0              # t1 = Chute + (Entrada / Chute)
        srli t0, t1, 1              # t0 = Novo Chute (Divide tudo por 2)

        addi t2, t2, -1             # Diminui o contador de iterações
        bnez t2, loop_sqrt          # Se não chegou a zero, repete o loop

        mul t1, t0, t0 
        bleu t1, a0, sqrt_ok
        addi t0, t0, -1 # floor

    sqrt_ok:
        mv a0, t0                   # Coloca o resultado final em a0

sqrt_end:
    ret


calculate_distance:

    addi sp, sp, -32 
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw s3, 12(sp)
    sw s4, 8(sp)

    mv s0, a0 # amostra
    mv s1, a1 # pedido
    mv s2, a2 # n
    li s3, 0 # counter
    li s4, 0 # sum

    distance_loop:
    
        bge s3, s2, end_distance_loop

        mv a0, s0
        jal ra, get_word
        lw t0, 0(s1)

        sub a0, a0, t0
        mv a1, a0
        jal ra, q_mul

        add s4, s4, a0

        addi s0, s0, 4
        addi s1, s1, 4
        addi s3, s3, 1

        j distance_loop

    end_distance_loop:
        mv a0, s4
        jal ra, q_sqrt

        lw ra, 28(sp)
        lw s0, 24(sp)
        lw s1, 20(sp)
        lw s2, 16(sp)
        lw s3, 12(sp)
        lw s4, 8(sp)
        addi sp, sp, 32
        ret

move_min:
    beq a0, a1, end_move_min
    lw t0, 0(a1)
    lw t1, 4(a1)

    shift_loop:
        bleu a1, a0, end_shift
        lw t2, -8(a1)
        lw t3, -4(a1)
        sw t2, 0(a1)
        sw t3, 4(a1)
        addi a1, a1, -8
        j shift_loop

    end_shift:
        sw t0, 0(a0)
        sw t1, 4(a0)

    end_move_min:
        ret

find_min:
    mv t0, a0
    lw t1, 0(t0) # menor distancia 

    addi t2, a0, 8 # next
    li t3, 1 # index

    iterate_min:

        bge t3, a1, end_find_min

        lw t4, 0(t2) # current distance

        bge t4, t1, next_min

        mv t1, t4
        mv t0, t2

        next_min:
            addi t2, t2, 8
            addi t3, t3, 1
            j iterate_min

    end_find_min:
        mv a0, t0
        ret

sort_samples:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)

    mv s0, a0
    mv s1, a1 # falta ordenar 
    mv s2, a2 # precisa apenas dos k menores

    sort_loop:
        blez s2, end_sort
        li t0, 1
        ble s1, t0, end_sort

        mv a0, s0
        mv a1, s1
        jal ra, find_min

        mv a1, a0
        mv a0, s0
        jal ra, move_min
        
        addi s0, s0, 8
        addi s1, s1, -1
        addi s2, s2, -1
        j sort_loop

    end_sort:
        lw ra, 12(sp)
        lw s0, 8(sp)
        lw s1, 4(sp)
        lw s2, 0(sp)
        addi sp, sp, 16
        ret
